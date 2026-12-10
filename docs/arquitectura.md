# Arquitectura de la app ELSA 360 (Flutter)

Contexto para trabajar en el código: cómo está organizada la app, qué convenciones seguir y cómo agregar un feature nuevo. Para colores, tipografías y espacios, ver [sistema-de-diseno.md](sistema-de-diseno.md).

> **Reglas de oro**
> 1. Arquitectura limpia por feature: `domain` ← `data` ← `presentation`. El dominio no conoce Flutter ni la capa de datos.
> 2. En pantalla solo se usa `core/theme` y `core/widgets`: nada de colores, tamaños ni estilos escritos a mano. Si falta un componente, se crea en `core/widgets`.
> 3. Ningún texto visible en el código: todo va en `AppStrings`.
> 4. No se agregan paquetes sin acordarlo antes.

---

## Índice

1. [Stack](#stack)
2. [Estructura de carpetas](#estructura-de-carpetas)
3. [Capas y dependencias](#capas-y-dependencias)
4. [Gestión de estado (bloc)](#gestión-de-estado-bloc)
5. [Inyección de dependencias (get_it)](#inyección-de-dependencias-get_it)
6. [Rutas y redirección](#rutas-y-redirección)
7. [Ambientes](#ambientes)
8. [Autenticación](#autenticación)
9. [Onboarding y primeros pasos](#onboarding-y-primeros-pasos)
10. [Errores](#errores)
11. [Tema y componentes](#tema-y-componentes)
12. [Textos y localización](#textos-y-localización)
13. [Generación de código](#generación-de-código)
14. [Pruebas](#pruebas)
15. [Cómo agregar un feature](#cómo-agregar-un-feature)
16. [Comandos](#comandos)
17. [Simulado y pendiente](#simulado-y-pendiente)

---

## Stack

| Área | Elección |
|---|---|
| Flutter / Dart | Flutter 3.50, Dart ^3.14. Se importa `package:material_ui/material_ui.dart`, no `flutter/material.dart`. |
| Estado | `flutter_bloc` (Bloc con eventos; sin Cubit) |
| Inyección | `get_it` (localizador `sl`) |
| Modelos | `json_serializable` + `json_annotation` (archivos `.g.dart`). **Sin freezed.** |
| Rutas | `Navigator` de Flutter con rutas nombradas + función de redirección propia (sin go_router) |
| Auth real | Amazon Cognito, Hosted UI con OAuth 2.0 + PKCE: `flutter_web_auth_2`, `http`, `crypto` |
| Almacenamiento seguro | `flutter_secure_storage` (tokens) |
| Tipografías e iconos | `google_fonts` (Archivo, Inter, Inter Tight); Phosphor Regular empaquetado en `assets/fonts` |
| Imágenes vectoriales | `flutter_svg` (logos en `assets/brand`) |

## Estructura de carpetas

```
lib/
  main.dart                 Arranque: AppConfig → initDependencies → ElsaApp
  app/
    app.dart                ElsaApp: MaterialApp, tema, AuthBloc global, escucha la sesión
    router/
      app_routes.dart       Nombres de ruta y argumentos (LoginArgs, RegisterArgs…)
      app_router.dart       onGenerateRoute (aplica la redirección) y CurrentRouteObserver
      auth_redirect.dart    Función pura: (estado de sesión, ruta) → ruta destino
  core/
    config/app_config.dart  Ambiente (local/qa/prod) y configuración de Cognito
    di/injection_container.dart  Registro de dependencias (get_it)
    error/                  Failure (base) y Result<T> (Ok / Err)
    l10n/app_strings.dart   Todos los textos (AppStrings + AppStringsEs)
    usecase/usecase.dart    UseCase<T, P> y NoParams
    theme/                  Tokens, colores, tipografías, ThemeData (ver sistema-de-diseno.md)
    widgets/                Componentes base Elsa* (barril: widgets.dart)
  features/
    auth/                   Acceso (completo, ver abajo)
    home/                   Inicio provisional
    design_system/          Galería de componentes (ruta /sistema-de-diseno)
test/
  features/<feature>/       Pruebas unitarias y de widget por feature
docs/                       Esta guía y el sistema de diseño
.env.example                Plantilla de variables por ambiente
```

Cada feature sigue la misma forma:

```
features/<feature>/
  domain/
    entities/        Clases puras de negocio (sin JSON, sin Flutter)
    repositories/    Interfaces (abstract interface class)
    usecases/        Un caso de uso por archivo
    validators/      Reglas puras (devuelven un enum de error, no textos)
  data/
    models/          @JsonSerializable + .g.dart, con toEntity()
    datasources/     Interfaces + implementaciones (reales y simuladas)
    repositories/    Implementación del repositorio del dominio
  presentation/
    bloc/<nombre>/   <nombre>_bloc.dart + part <nombre>_event.dart + part <nombre>_state.dart
    pages/           Una página por ruta (crea su bloc con sl)
    widgets/         Piezas propias del feature
```

## Capas y dependencias

```
presentation ──usa──▶ domain ◀──implementa── data
     │                  ▲
     └── bloc llama a casos de uso; nunca a data directamente
```

- **domain**: entidades, interfaces de repositorio, casos de uso y validadores. No importa nada de `data`, ni Flutter ni paquetes de terceros.
- **data**: modelos (JSON ↔ entidad), fuentes de datos (API, SDK, almacenamiento) e implementación del repositorio. Las fuentes lanzan excepciones propias (p. ej. `AuthException`). **El repositorio las atrapa y devuelve `Result`**: hacia arriba nunca sube una excepción.
- **presentation**: blocs que llaman casos de uso; páginas y widgets que solo leen el estado y despachan eventos.

### Casos de uso

```dart
class SignInWithEmail extends UseCase<AuthSession, SignInWithEmailParams> {
  const SignInWithEmail(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call(SignInWithEmailParams params) =>
      _repository.signInWithEmail(email: params.email.trim(), password: params.password);
}
```

- Un archivo por caso de uso; parámetros en una clase `XParams` si hay más de uno.
- Sin parámetros: `NoParams`. Los síncronos (p. ej. `GetAvailableProviders`) no extienden `UseCase`.

### Repositorio y sesión

`AuthRepository` expone `sessionChanges` (stream) y `currentSession`. Toda operación que cambia la sesión la **publica en el stream**; el `AuthBloc` la escucha y la app redirige. Los blocs de formulario no navegan por su cuenta tras entrar: lo decide la redirección.

## Gestión de estado (bloc)

Convenciones obligatorias:

1. **Bloc con eventos** (no Cubit). Evento y estado en archivos `part`:
   ```
   login/login_bloc.dart      part 'login_event.dart'; part 'login_state.dart';
   login/login_event.dart     part of 'login_bloc.dart';
   login/login_state.dart     part of 'login_bloc.dart';
   ```
2. **Eventos**: `sealed class XEvent` con subclases `final class` que llevan variables.
   Los eventos internos (p. ej. un temporizador) se declaran privados (`_VerifyCooldownTicked`).
3. **Estado**: **una sola clase con variables** (no uniones), con un enum de estado y `copyWith`:
   ```dart
   enum LoginStatus { initial, submitting, success, failure }

   final class LoginState {
     const LoginState({this.email = '', this.status = LoginStatus.initial, this.failure, this.showErrors = false});
     final String email;
     final LoginStatus status;
     final AuthFailure? failure;
     final bool showErrors;

     // Validación derivada: se muestra solo después del primer intento.
     ValidationError? get emailError => showErrors ? AuthValidators.email(email) : null;

     LoginState copyWith({String? email, LoginStatus? status,
         AuthFailure? Function()? failure, bool? showErrors}) => LoginState(
       email: email ?? this.email,
       status: status ?? this.status,
       failure: failure != null ? failure() : this.failure,   // permite poner null
       showErrors: showErrors ?? this.showErrors,
     );
   }
   ```
   - Los campos que pueden volver a `null` usan `T? Function()?` en `copyWith`.
   - Los errores de campo son getters derivados de `showErrors` + validadores del dominio.
4. **Dependencias por constructor** con parámetros nombrados privados (`required this._signUp`).
5. **Ámbito**:
   - `AuthBloc` es **global** (singleton, lo crea `ElsaApp` y lo entrega con `BlocProvider.value`).
   - Los blocs de pantalla se crean en la página: `BlocProvider(create: (_) => sl<LoginBloc>())`.
6. Las vistas usan `BlocBuilder` / `BlocConsumer` / `context.select`; los `TextEditingController` viven en un `State` cuando el formulario puede desmontarse (p. ej. tras la vista de carga).

## Inyección de dependencias (get_it)

Todo se registra en [`core/di/injection_container.dart`](../lib/core/di/injection_container.dart):

```dart
Future<void> initDependencies({AppConfig? config, AuthRemoteDataSource? authRemote, SocialAuthDataSource? socialAuth})
```

| Tipo | Registro |
|---|---|
| `AppConfig`, `http.Client` | singleton |
| Fuentes de datos, repositorios, casos de uso | `registerLazySingleton` |
| `AuthBloc` | `registerLazySingleton` (con `dispose`) |
| Blocs de formulario | `registerFactory` (uno nuevo por pantalla) |

- La elección real/simulado se hace aquí según el ambiente (`appConfig.usesCognito`).
- En pruebas se llama `initDependencies(...)` con las fuentes simuladas sin latencia; `sl.reset()` limpia entre pruebas.

## Rutas y redirección

- Nombres en [`AppRoutes`](../lib/app/router/app_routes.dart): `/` (arranque), `/login`, `/registro`, `/verificar`, `/recuperar`, `/cuenta-desactivada`, `/inicio`, `/bienvenida` (dispositivo de entrada), `/dispositivos` (desde Inicio), `/sistema-de-diseno`.
- Argumentos tipados por ruta (`LoginArgs`, `RegisterArgs`, `ResetPasswordArgs`).
- [`authRedirect(status, location)`](../lib/app/router/auth_redirect.dart) es **pura y probada**. Devuelve la ruta destino o `null` si se permite:

| Estado de sesión | Destino |
|---|---|
| `unknown` | `/` (vista de carga) |
| `unauthenticated` | `/login` (se permiten `/registro` y `/recuperar`) |
| `pendingVerification` | `/verificar` |
| `deactivated` | `/cuenta-desactivada` |
| `termsPending` | se queda en Entrada/Crear cuenta o va a Inicio; la hoja de términos se abre encima |
| `authenticated` | `/inicio` |
| cualquiera | `/sistema-de-diseno` siempre permitido |

- Por encima está [`appRedirect(status, stage, location)`](../lib/app/router/app_redirect.dart), también pura y probada (`app_redirect_test.dart`). Si no hay sesión delega en `authRedirect`; con sesión mira la etapa de onboarding (`OnboardingGateBloc`, global):

| Sesión | Etapa onboarding | Destino |
|---|---|---|
| sin sesión | — | `/login` |
| `authenticated` / `termsPending` | `unknown` | `/` (cargando progreso) |
| `authenticated` / `termsPending` | `entryPending` (quedan pasos con pantalla y no se cerraron en esta apertura) | `/bienvenida` (primeros pasos en páginas) |
| `authenticated` / `termsPending` | `done` | `/inicio` (y `/dispositivos`) |

- Se aplica en dos sitios: en `AppRouter.onGenerateRoute` (navegación directa) y en `ElsaApp` cuando cambia la sesión (`pushNamedAndRemoveUntil`). `CurrentRouteObserver` recuerda la ruta actual (ignora hojas y diálogos).

## Ambientes

Se eligen en compilación con `--dart-define-from-file` (nativo de Flutter, sin paquete):

```bash
flutter run                                  # local: acceso simulado
flutter run --dart-define-from-file=.env.qa  # QA: Cognito real
flutter run --dart-define-from-file=.env.prod
```

- Variables (ver [`.env.example`](../.env.example)): `APP_ENV`, `COGNITO_REGION`, `COGNITO_USER_POOL_ID`, `COGNITO_APP_CLIENT_ID`, `COGNITO_DOMAIN`, `COGNITO_REDIRECT_URI`, `COGNITO_SCOPES`.
- `AppConfig.fromEnvironment()` las lee; `validate()` hace fallar el arranque si un ambiente real está incompleto o si el callback no usa el esquema `elsa360://`.
- Los `.env.*` reales **no se versionan** (`.gitignore`); solo `.env.example`. En VS Code hay configuraciones de lanzamiento por ambiente en `.vscode/launch.json`.
- QA usa el callback `elsa360://elsa360.com/grant` (ya registrado en el App Client). El esquema `elsa360` está registrado en `AndroidManifest.xml` (`CallbackActivity` de `flutter_web_auth_2`); iOS no necesita configuración.

## Autenticación

| Pieza | Real (qa/prod) | Simulada (local/tests) |
|---|---|---|
| Google / Apple | `CognitoSocialAuthDataSource`: Hosted UI con `identity_provider=Google` / `SignInWithApple`, PKCE S256, verificación de `state`, intercambio en `/oauth2/token`, comprobación de `iss` y `aud` del ID token | `FakeSocialAuthDataSource` |
| Tokens | `SecureCognitoTokenStorage` (Keychain / almacenamiento cifrado); se refrescan al restaurar; salir los borra y revoca el refresh token | `InMemoryCognitoTokenStorage` |
| Correo, registro, verificación, recuperación, términos, reactivar | — (pendiente) | `FakeAuthRemoteDataSource` |

Datos de prueba del simulador (documentados en `fake_auth_remote_data_source.dart`): cuenta `laura.gomez@ejemplo.co` / `elsa1234`; correos que fuerzan estados (`vencido@`, `sinconexion@`, `sinpermiso@`, `desactivada@`, `terminos@` en `ejemplo.co`); código `123456`; referido `LAURA7Q`.

## Onboarding y primeros pasos

Feature `features/onboarding/`, mismas capas que auth.

- **Primeros pasos al abrir la app** (`/bienvenida`, `OnboardingPage`): cada vez que se carga el progreso (abrir la app con sesión o entrar) y queda algún paso con pantalla sin hacer (`OnboardingProgress.pendingEntrySteps`), se abre un `PageView` con **solo los pasos pendientes, cada uno en su página**, en este orden: objetivos (las páginas del asistente: objetivo → cuéntanos de ti → disponibilidad → resumen) → «Completa tus datos» (solo los datos básicos que sigan faltando) → «Último paso» (dispositivos).
  - `OnboardingFlowBloc` fija los pasos al abrir, lleva el actual y cierra: «Saltar» pasa al siguiente; al terminar o saltar el último, `completeEntry()` las cierra **solo en esta apertura** y el redirect lleva a Inicio.
  - `entryCompleted` se vuelve a `false` en `OnboardingRepository.load`: mientras queden pasos, las páginas vuelven a salir en la siguiente apertura.
  - El `BasicDataBloc` de la página de datos es perezoso: se crea al llegar a ella, después de «Cuéntanos de ti», para pedir solo lo que falte (p. ej. el sexo).
- **Primeros pasos** (Inicio y Perfil): tarjeta con 8 pasos; los completados se derivan del progreso (datos básicos completos, dispositivo conectado, plan creado). Los pasos sin pantalla muestran «Muy pronto».
- **Gate de datos básicos** (`BasicDataSheet`): pide solo los campos que faltan.
- **Asistente de entrenamiento** (`TrainingWizardSheet` + `TrainingWizardBloc`): **un único estado** con paso actual, respuestas, siguiente/atrás, validación por paso e indicador de páginas. `WizardFlow` (dominio, puro) decide pasos visibles y omitibles («Cuéntanos de ti» se salta si los datos ya estaban). Atrás conserva respuestas; cerrar guarda el borrador y al reabrir se retoma en el mismo paso.
- **Persistencia**: `OnboardingRepository` guarda en remoto (simulado) y luego en local (`SecureOnboardingLocalDataSource`, clave por usuario con `flutter_secure_storage`); si falla el guardado devuelve `Err` y el progreso no cambia. Publica `progressChanges`, que escuchan el gate global y los blocs.
- **Permisos**: `HealthPermissionService` (interfaz; `FakeHealthPermissionService`). Si se niega Apple Health el estado queda `denied` y la pantalla ofrece abrir Ajustes. Apple Health solo se ofrece en iOS.
- Datos simulados en `fake_onboarding_remote_data_source.dart` (usuarios semilla, catálogo de objetivos, cálculo de FTP, conmutadores `failSaves` / `failingIntegrations`).

## Errores

- `Failure` (base) → cada feature define el suyo (p. ej. `AuthFailure` con `AuthFailureType`).
- `Result<T>` = `Ok<T>(value)` | `Err<T>(failure)`; se consume con `switch` o `fold`.
- La capa de datos lanza excepciones propias (`AuthException(code)`); el repositorio las traduce a `Failure`.
- Presentación traduce `Failure` y `ValidationError` a textos con extensiones sobre `AppStrings` (p. ej. `auth_messages.dart`). Un fallo `cancelled` (la persona cerró el navegador) no muestra error.

## Tema y componentes

- Oscuro por defecto; el claro solo con el botón de tema (`ElsaThemeToggle`).
- Acceso: `context.elsaColors.textBrand`, `context.elsaText.titleSection`, tokens `ElsaSpace`, `ElsaRadius`, `ElsaSize`, `ElsaMotion`…
- Componentes con prefijo `Elsa` desde `core/widgets/widgets.dart` (botones, campos, checkbox, chips, avisos, hojas, navegación, tarjetas, progreso, estados…). `ElsaPressable` da hover, presionado, foco y deshabilitado comunes.
- Componentes propuestos (no están en Penpot, pendientes de diseño): `ElsaRulerPicker`, selector numérico con regla deslizable, «−» y «+», vibración en cada paso y semántica de control deslizante; lo usan peso y estatura (`WeightHeightFields`). `ElsaWheelDatePicker`, fecha con tres ruedas (día · mes · año) que ajusta los días al mes y respeta los límites; lo usa la fecha de nacimiento (`BirthDatePicker`, con la edad debajo).
- Si un diseño necesita algo que no existe, se crea en `core/widgets` (documentado con su nombre en Penpot) y se muestra en la galería `/sistema-de-diseno`.
- Movimiento: respetar `ElsaMotion.reduce(context)`.
- Marca: el logo oficial está en `assets/logos/` (SVG y PNG en blanco, negro y verde); `ElsaLogo` usa el SVG verde teñido con `color.logo`. Los originales de Illustrator (`assets/vectores-ai/`) son fuente de diseño y **no** se empaquetan en la app.
- Icono de instalación y pantalla de arranque nativa (Android e iOS) se generan con `python3 tool/generate_app_icons.py` (necesita `rsvg-convert` y `magick`). Si cambia el logo, se vuelve a ejecutar; no hace falta ningún paquete.

## Textos y localización

- Todo texto visible está en [`core/l10n/app_strings.dart`](../lib/core/l10n/app_strings.dart): `abstract class AppStrings` + `AppStringsEs`.
- Acceso: `context.strings.loginTitle`; textos con datos son métodos (`s.verifySubtitle(email)`).
- Para otro idioma: nueva subclase entregada con `AppStringsScope`. Si se adopta gen-l10n, cada getter pasa a una clave ARB con el mismo nombre.
- Los textos que no vienen de Penpot llevan el comentario `// propuesto` (pendientes de revisión por diseño).
- Los validadores del dominio devuelven enums (`ValidationError`), nunca textos.

## Generación de código

Después de crear o cambiar un modelo `@JsonSerializable`:

```bash
dart run build_runner build
```

Los `.g.dart` se versionan. Convención de modelos: `fieldRename: FieldRename.snake` cuando la API usa snake_case, `toEntity()` hacia el dominio.

## Pruebas

| Tipo | Qué cubre | Ejemplo |
|---|---|---|
| Unitarias de dominio | validadores, redirección | `auth_validators_test.dart`, `auth_redirect_test.dart` |
| Unitarias de bloc | transiciones de estado con el repositorio real + fuentes simuladas | `auth_bloc_test.dart` |
| Unitarias de datos | Cognito con `MockClient` de `http/testing.dart` y navegador simulado | `cognito_social_auth_data_source_test.dart` |
| Widget | pantallas y flujos completos sobre `ElsaApp` | `login_page_test.dart`, `register_page_test.dart`, `onboarding_flow_test.dart` |

Pautas:
- `initTestDependencies()` (en `auth_test_helpers.dart`) registra fuentes simuladas sin latencia.
- `ElsaApp(useGoogleFonts: false)` para no descargar fuentes.
- No usar `pumpAndSettle` con la vista de carga (animación infinita): usar `settle(tester)` / `pump` con duración.
- `OnboardingWorld` (en `onboarding_test_helpers.dart`) conserva las fuentes simuladas entre reinicios para probar «cerrar y volver a abrir la app». Dentro de `testWidgets`, reiniciar con `tester.runAsync(world.restart)`: `sl.reset` cierra blocs y se cuelga bajo el tiempo simulado.
- En tests de bloc, crear la espera (`stream.firstWhere`) **antes** de despachar el evento.

## Cómo agregar un feature

1. **Dominio**: entidades → interfaz de repositorio → casos de uso → validadores (con pruebas).
2. **Datos**: modelos `@JsonSerializable` (+ `build_runner`) → fuente de datos (interfaz + simulada) → `XRepositoryImpl` que devuelve `Result`.
3. **Presentación**: un bloc por pantalla o flujo (evento/estado en `part`, estado único con `copyWith`) → páginas que crean el bloc con `sl` → widgets solo con `core/theme` y `core/widgets`.
4. **Textos** en `AppStrings` (+ `AppStringsEs`).
5. **DI**: registrar en `initDependencies` (fuentes y repos `lazySingleton`, blocs `factory`).
6. **Rutas**: nombre en `AppRoutes`, caso en `AppRouter._page`, y si afecta el acceso, ajustar `authRedirect` + su prueba.
7. **Pruebas**: unitarias del bloc y validadores; de widget del flujo.
8. `flutter analyze` sin avisos y `flutter test` en verde.

## Comandos

```bash
flutter pub get
dart run build_runner build          # modelos .g.dart
flutter analyze                      # debe salir "No issues found!"
flutter test
flutter run --dart-define-from-file=.env.qa
flutter build apk --dart-define-from-file=.env.prod
```

## Simulado y pendiente

- **Simulado**: correo/contraseña, registro, verificación, recuperación, términos y reactivar cuenta (`FakeAuthRemoteDataSource`); backend de onboarding, conexión de dispositivos y permiso de salud (`FakeOnboardingRemoteDataSource`, `FakeHealthPermissionService`). Inicio es provisional.
- **Cognito QA**: Google funciona con `elsa360://elsa360.com/grant`; **Apple** falta habilitarlo en el App Client.
- **Pendiente**: abrir Términos y Privacidad (faltan URL y paquete), `/logout` de la Hosted UI, configuración de macOS (Keychain) y web (página de callback), backend para términos y perfil tras el acceso social.
