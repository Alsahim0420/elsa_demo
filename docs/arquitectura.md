# Arquitectura de la app ELSA 360 (Flutter)

Contexto para trabajar en el código: cómo está organizada la app, qué convenciones seguir y cómo agregar un feature nuevo. Para colores, tipografías y espacios, ver [sistema-de-diseno.md](sistema-de-diseno.md).

> **Reglas de oro**
> 1. Arquitectura limpia por feature: `domain` ← `data` ← `presentation`. El dominio no conoce Flutter ni la capa de datos.
> 2. En pantalla solo se usa `core/theme` y `core/widgets`: nada de colores, tamaños ni estilos escritos a mano. Si falta un componente, se crea en `core/widgets`.
> 3. Ningún texto visible en el código: todo va en `AppStrings`.
> 4. No se agregan paquetes sin acordarlo antes.
> 5. **Por ahora la app implementa solo la vista móvil** de Penpot: los tableros de escritorio y tableta se descartan (en pantallas anchas se ve la versión móvil). No hay layouts adaptativos ni breakpoints en las pantallas de los features.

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
10. [Objetivos y plan](#objetivos-y-plan)
11. [Inicio](#inicio)
12. [Entrenamiento](#entrenamiento)
13. [Actividades e integraciones](#actividades-e-integraciones)
14. [Perfil, datos y zonas](#perfil-datos-y-zonas)
15. [Coach IA](#coach-ia)
16. [Feed social](#feed-social)
17. [Clubes](#clubes)
18. [Retos](#retos)
19. [Eventos](#eventos)
20. [Notificaciones](#notificaciones)
21. [Pagos y suscripción](#pagos-y-suscripción)
22. [Club ELSA](#club-elsa)
23. [Errores](#errores)
24. [Tema y componentes](#tema-y-componentes)
25. [Textos y localización](#textos-y-localización)
26. [Generación de código](#generación-de-código)
27. [Pruebas](#pruebas)
28. [Cómo agregar un feature](#cómo-agregar-un-feature)
29. [Comandos](#comandos)
30. [Simulado y pendiente](#simulado-y-pendiente)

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
| Almacenamiento seguro | `flutter_secure_storage` (llave de Hive y datos pequeños de otros features) |
| Offline first | `hive` + `hive_flutter`: cajas cifradas con AES-256 (`SecureHive`), guardan el JSON de los modelos (sin adaptadores ni generadores de Hive) |
| API | `http` con `ApiClient` (`core/network`): Bearer, refresh ante 401, `Idempotency-Key` UUIDv7 y errores del contrato como `ApiException` |
| Tipografías e iconos | `google_fonts` (Archivo, Inter, Inter Tight); Phosphor Regular empaquetado en `assets/fonts` |
| Imágenes vectoriales | `flutter_svg` (logos en `assets/brand`) |
| Archivos | `file_picker` (elegir el GPX de una ruta). El GPX se lee sin paquetes extra (`GpxParser`). |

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
    network/                ApiClient, ApiException, AccessTokenProvider y uuidV7
    storage/secure_hive.dart  Hive cifrado (llave en Keychain / Keystore)
    error/                  Failure (base) y Result<T> (Ok / Err)
    l10n/app_strings.dart   Todos los textos (AppStrings + AppStringsEs)
    domain/                 Tipos que comparten varios features (CursorPage, PersonRef)
    usecase/usecase.dart    UseCase<T, P> y NoParams
    theme/                  Tokens, colores, tipografías, ThemeData (ver sistema-de-diseno.md)
    widgets/                Componentes base Elsa* (barril: widgets.dart)
  features/
    auth/                   Acceso (completo, ver abajo)
    onboarding/             Onboarding y primeros pasos
    goals/                  Objetivos, plan de carrera y sesiones (Penpot · 03)
    home/                   Inicio y contenedor de pestañas (Penpot · 04, solo móvil)
    training/               Entreno · Hoy y Semana (Penpot · 05, solo móvil)
    integrations/           Dispositivos, vuelta de OAuth y permiso de salud (Penpot · 06, solo móvil)
    live_tracking/          Compartir mi ubicación y seguimiento activo (Penpot · 06, solo móvil)
    profile/                Perfil: fuente única de los datos de la persona, Mi Perfil, datos y zonas (Penpot · 07, solo móvil)
    coach/                  Coach IA: equipo, conversación por partes y propuestas de ajuste (Penpot · 08, solo móvil)
    social/                 Feed, publicaciones, comentarios, seguir y moderación (Penpot · 09, solo móvil)
    clubs/                  Clubes: Comunidad, detalle, miembros y roles, contenido y beneficio (Penpot · 10, solo móvil)
    challenges/             Retos de ELSA y de los clubes: lista, detalle, ranking, avance y celebración (Penpot · 11, solo móvil)
    events/                 Eventos y salidas: agenda, detalle, inscripción, pagos, gestión, Mis QRs y puerta (Penpot · 12, solo móvil)
    notifications/          Campana, bandeja, avisos, push y recordatorios del teléfono, permiso (Penpot · 13, solo móvil)
    billing/                Pro: derechos de acceso, comparación, muro, compra, Mi plan, regalos y restaurar (Penpot · 14, solo móvil)
    club_elsa/              Club ELSA: puntos, niveles, beneficios, ranking, referidos, tienda, carrito y pedidos (Penpot · 18, solo móvil)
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

- Nombres en [`AppRoutes`](../lib/app/router/app_routes.dart): `/` (arranque), `/login`, `/registro`, `/verificar`, `/recuperar`, `/cuenta-desactivada`, `/inicio`, `/bienvenida` (dispositivo de entrada), `/dispositivos` (desde Inicio), `/sistema-de-diseno`, y de objetivos `/objetivo`, `/plan-de-carrera/nuevo`, `/mi-propia-carrera`, `/plan-de-carrera/datos`, `/plan-de-carrera`, `/sesion`, y de integraciones `/integraciones` (Dispositivos, ACT-003), `/integraciones/vuelta` (vuelta de OAuth, ACT-004), `/integraciones/salud` (permiso de salud, ACT-006) y `/compartir-ubicacion` (ACT-007/008), y de perfil `/perfil/editar` (PER-006), `/perfil/datos` (PER-007), `/perfil/zonas` (PER-012), `/perfil/disponibilidad` (PER-013), `/perfil/nutricion` (PER-016), `/perfil/preferencias` (PER-014) y `/perfil/privacidad` (PER-015), y del coach `/coach/conversacion` (COA-004 fuera del shell, para entrar desde `/sesion`) y del feed social `/deportistas` (FEED-011), `/publicacion` (detalle), `/deportista` (perfil público), `/publicar` y `/publicacion/visibilidad` (FEED-014), y de clubes `/clubes` (buscar), `/club` (CLUB-023), `/club/datos` (crear o editar), `/club/miembros`, `/club/chat` (CLUB-029), `/club/beneficio` (CLUB-034), `/club/beneficio/codigo` (CLUB-035) y `/club/publicar` (CLUB-032, nuevo destacado), y de eventos `/eventos` (EVT-002/003 como pantalla propia), `/eventos/pasados`, `/evento` (EVT-010), `/evento/datos` (EVT-005 y EVT-004, crear o editar; también CLUB-030), `/evento/gestion` (EVT-014/015/016), `/evento/validar` (EVT-026), `/mis-qrs` (EVT-024) y `/mis-qrs/entrada` (EVT-025), y de retos `/reto` (RET-009 a RET-014; `ChallengeArgs` puede abrir una pestaña) y `/reto/datos` (CLUB-031, crear o editar) (todas en `AppRoutes.signedIn`). Mi Perfil (PER-004/005) no es ruta: es la pestaña Perfil de `/inicio`; «Tu equipo» y la conversación del coach tampoco: son la pestaña Coach. `/dispositivos` sigue siendo la pantalla de dispositivos del onboarding.
- Argumentos tipados por ruta (`LoginArgs`, `RegisterArgs`, `ResetPasswordArgs`, `HomeArgs`, `GoalArgs`, `RacePlanArgs`, `SessionArgs`, `OAuthReturnArgs(provider, linkedElsewhere:)`, `ZonesArgs(sport:, metric:)`, `CoachChatArgs(agentId:, origin:, sessionId:)`, `PostArgs(postId, focusComment:)`, `AthleteArgs(athleteId)`, `ComposePostArgs(sessionId:, achievement:)`, `PostVisibilityArgs(title:, selected:)`, `ClubArgs(clubId, name:, section:)`, `ClubFormArgs`, `ChallengeArgs(challengeId, tab:)`, `ChallengeFormArgs(clubId, editing:)`, `ClubContentFormArgs(clubId)`, `EventsArgs(mine:)`, `EventArgs(eventId)`, `EventFormArgs(eventId:, clubId:)`, `TicketArgs(ticket)`, `ClubBenefitCodeArgs`). `/perfil/zonas` sin argumentos abre Ciclismo · Potencia. Una ruta de objetivos, de un club, `/evento`, `/evento/gestion` o `/mis-qrs/entrada` sin sus argumentos abre Inicio; `/integraciones/vuelta` sin argumentos abre Dispositivos.
- **Notificaciones no tiene rutas**: la bandeja (NOT-005) y «Activar notificaciones» (NOT-001) son hojas sobre `/inicio`, y tocar una notificación abre una ruta que ya existe (ver [Notificaciones](#notificaciones)).
- **Pagos**: `/pro` (comparación, `ProArgs(feature:)`), `/pro/compra` (asistente, `CheckoutArgs(feature:, mode:, planId:)`), `/mi-plan`, `/mi-plan/canjear` y `/mi-plan/restaurar`. El muro (PAG-003), la ventana del chip (PAG-001), Cambiar de plan (PAG-014) y Cancelar (PAG-015) son hojas o diálogos. Con `feature`, al terminar la compra se vuelve a la función; sin ella, a Inicio.
- `/inicio` es el contenedor de la app con sesión (`HomeShellPage`): barra superior, navegación inferior y un `IndexedStack` con las seis pestañas (`HomeTab`: Inicio, Entreno, Coach, Comunidad, Club ELSA, Perfil; Club ELSA entró con la sección 18, antes de Perfil). `HomeArgs(tab:)` abre una pestaña concreta. Las pestañas no son rutas: cada una conserva su estado al cambiar, y las pantallas de detalle (`/sesion`, `/objetivo`…) se abren encima con el `Navigator` principal. No hay `Navigator` por pestaña ni go_router.
- Entreno tiene secciones con chips (`TrainingSection`: Hoy, Semana, Histórico, Nutrición, Bienestar) que tampoco son rutas: las guarda el contenedor. `HomeArgs(tab: HomeTab.training, trainingSection: TrainingSection.week)` abre Entreno en Semana; el calendario de la barra superior hace lo mismo.
- [`authRedirect(status, location)`](../lib/app/router/auth_redirect.dart) es **pura y probada** (no cambió con el perfil: desactivar la cuenta deja `deactivated` y eliminarla o cerrar sesión, `unauthenticated`). Devuelve la ruta destino o `null` si se permite:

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
| `authenticated` / `termsPending` | `done` | `/inicio` (y `/dispositivos` y las rutas de objetivos), tenga o no objetivo: «sin objetivo» se resuelve dentro de Inicio con la tarjeta «Define tu meta» |

- Se aplica en dos sitios: en `AppRouter.onGenerateRoute` (navegación directa) y en `ElsaApp` cuando cambia la sesión (`pushNamedAndRemoveUntil`). `CurrentRouteObserver` recuerda la ruta actual (ignora hojas y diálogos).
- **Notificación tocada sin sesión**: `authRedirect` y `appRedirect` no cambiaron. `canOpenDestination(status, stage)` (en `app_redirect.dart`, probada) solo dice que sí con `authenticated` y el onboarding `done` (con `termsPending` la hoja de términos está encima). Si no, `ElsaApp` guarda el destino (`PendingDestination`, en memoria) y lo abre encima de Inicio en cuanto se puede, tras la redirección normal.

## Ambientes

Se eligen en compilación con `--dart-define-from-file` (nativo de Flutter, sin paquete):

```bash
flutter run                                  # local: acceso simulado
flutter run --dart-define-from-file=.env.dev # dev: Cognito real (faltan sus datos)
flutter run --dart-define-from-file=.env.qa  # QA: Cognito real
flutter run --dart-define-from-file=.env.prod
```

- Variables (ver [`.env.example`](../.env.example)): `APP_ENV` (`dev`, `qa` o `prod`), `API_BASE_URL`, `COGNITO_REGION`, `COGNITO_USER_POOL_ID`, `COGNITO_APP_CLIENT_ID`, `COGNITO_DOMAIN`, `COGNITO_REDIRECT_URI`, `COGNITO_SCOPES`.
- `AppConfig.fromEnvironment()` las lee; `validate()` hace fallar el arranque si un ambiente real está incompleto, si `API_BASE_URL` no es https o si el callback no usa el esquema `elsa360://`.
- URL de las APIs (`AppConfig.apiBaseUrl`; `config.api('/ruta')` arma cada endpoint):

| Ambiente | `API_BASE_URL` |
|---|---|
| dev | `https://api.dev.elsa360.com` |
| QA | `https://api.qa.elsa360.com` |
| prod | `https://api.elsa360.com` |

  Hoy solo auth la usa (ver [Autenticación](#autenticación)); el resto de fuentes remotas siguen simuladas. Para conectar un feature, su `RemoteDataSource` real recibe `ApiClient` por la DI, llama las rutas del contrato de su sección y traduce `ApiException` a su propia excepción. El avance por API está en `apis_por_vista.csv` (`python3 tool/avance_apis.py` arma el resumen por vista).
- Los `.env.*` reales **no se versionan** (`.gitignore`); solo `.env.example`. En VS Code hay configuraciones de lanzamiento por ambiente en `.vscode/launch.json`.
- QA usa el callback `elsa360://elsa360.com/grant` (ya registrado en el App Client). El esquema `elsa360` está registrado en `AndroidManifest.xml` (`CallbackActivity` de `flutter_web_auth_2`); iOS no necesita configuración.

## Autenticación

| Pieza | Real (dev/qa/prod) | Simulada (local/tests) |
|---|---|---|
| Correo, registro, verificación, recuperación, términos, reactivar, desactivar y salir | `ApiAuthRemoteDataSource` contra la API (contrato v0.27.0, secciones `auth` y `account`) | `FakeAuthRemoteDataSource` |
| Google / Apple | `CognitoSocialAuthDataSource`: Hosted UI con `identity_provider=Google` / `SignInWithApple`, PKCE S256, verificación de `state`, intercambio en `/oauth2/token`, comprobación de `iss` y `aud` del ID token. Luego la API completa la sesión (`resolveSession`) | `FakeSocialAuthDataSource` |
| Tokens | `HiveCognitoTokenStorage` (caja `auth` cifrada). Trae solos los que hubiera en `SecureCognitoTokenStorage` de versiones anteriores | `InMemoryCognitoTokenStorage` |
| Token para la API | `CognitoAccessTokenProvider`: refresca en Cognito si está por vencer o tras un 401; varios pedidos comparten un refresh; sin red conserva los tokens | — |
| Sesión guardada (offline first) | `HiveAuthLocalDataSource` (misma caja) | `InMemoryAuthLocalDataSource` |
| Referidos | Siguen simulados: el contrato no tiene sus endpoints | `FakeAuthRemoteDataSource` |

Endpoints que usa la app:

| Operación | Endpoint |
|---|---|
| Entrar con correo | `POST /v1/auth/password/login` (`channel: mobile`) → tokens del proveedor |
| Sesión | `GET /v1/account` (nombre, desactivada y fecha para reactivar) + `GET /v1/account/consents` (términos pendientes) |
| Registro | `POST /v1/auth/signup` (202; la cuenta se crea con la primera llamada con sesión) |
| Verificar | `POST /v1/auth/signup/confirmation`, luego entra con la contraseña que quedó **solo en memoria** y registra `tos` / `privacy` con `surface: signup` |
| Reenviar código | `POST /v1/auth/signup/resend` (uno cada 120 s) |
| Recuperar contraseña | `POST /v1/auth/password/forgot` y `POST /v1/auth/password/reset` |
| Aceptar términos | `POST /v1/account/consents` por cada pendiente (`Idempotency-Key`) |
| Reactivar | `POST /v1/account/reactivation` |
| Desactivar y eliminar | `DELETE /v1/account` (30 días para reactivar; el contrato no tiene borrado inmediato). Desactivar conserva los tokens para poder reactivar; eliminar además sale |
| Salir | `POST /v1/auth/logout` con Bearer y revocar el refresh token en `/oauth2/revoke` (el servidor no lo revoca con Bearer) |

**Offline first.** `AuthRepositoryImpl` guarda cada sesión que llega del servidor. Al abrir la app publica primero la guardada (se entra sin esperar la red) y después la del servidor; sin conexión se queda con la guardada. El registro pendiente de verificar solo vive en el teléfono, así que sobrevive a cerrar la app (pero la contraseña no: si se cerró, después de verificar se entra a mano). Salir y eliminar borran la caché. Si el teléfono no puede escribir, la sesión sigue en memoria.

**Errores del contrato** (`ApiAuthRemoteDataSource.toAuthException`): `AUTH_INVALID_CREDENTIALS`, `AUTH_CODE_INVALID`, `LIM_RATE_LIMITED` (con `Retry-After`), `AUTH_LINK_REQUIRED` y `AUTH_PASSWORD_RESET_REQUIRED` (textos propuestos), `AUTH_FORBIDDEN` / `AUTH_ACCOUNT_DEACTIVATED` → sin acceso, vencidos y `AUTH_REAUTH_REQUIRED` → «venció», 5xx y sin red → «Algo salió mal» con Reintentar.

**Por confirmar con backend** (la colección no trae ejemplos de respuesta): los campos de la cuenta (`id`, `email`, `full_name`, `status`, `deactivated_at`, `grace_ends_at`), los de cada consentimiento (`type`, `action`, `outdated`) y qué tipos son «Términos y Privacidad» (`ConsentModel.termsTypes`: `tos` y `privacy`), el cuerpo de los tokens del login (`id_token`, `access_token`, `refresh_token`) y la forma del error (`{"code"}` o `{"error": {"code"}}`; se aceptan ambas). Si la lista de consentimientos no se entiende no bloquea la entrada. También falta confirmar que el refresh token del login con contraseña sirve en `/oauth2/token` del mismo App Client.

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

## Objetivos y plan

Feature `features/goals/` (Penpot · «03 · Objetivos y plan»), mismas capas.

| Pantalla (Penpot) | Dónde | Bloc |
|---|---|---|
| OBJ-006 Puerta del objetivo + «Crear «X» con sugerencias» | hoja `showGoalGate` | `GoalGateBloc` |
| OBJ-005/001 Detalle, OBJ-008 Ranking, OBJ-007 Aviso de reemplazo | `/objetivo` | `GoalDetailBloc` |
| OBJ-016 Plan de Carrera (entrada) | `/plan-de-carrera/nuevo` | — |
| OBJ-017/012 Mi propia carrera (rutas, GPX, generando, evento guardado) | `/mi-propia-carrera` | `OwnRaceBloc` |
| OBJ-018 Datos del plan de carrera | `/plan-de-carrera/datos` | `RacePlanSetupBloc` |
| OBJ-019/014 Plan de carrera, OBJ-020 Vista previa Freemium, cambio de fecha | `/plan-de-carrera` | `RacePlanBloc` |
| OBJ-010/009 Sesión, OBJ-011 Reprogramar (muro Pro) | `/sesion` | `SessionDetailBloc` |
| Tarjeta provisional en Inicio · Entreno (propuesta) | `TrainingEntryCard` | `WeekSessionsBloc` |

- **Flujo del catálogo**: buscar → elegir → detalle → «Unirse al Objetivo» (si hay otro plan, antes el aviso de reemplazo) → datos del plan (recorrido, «Subir GPX», peso) → «Generar mi plan» → plan.
- **Generar el plan** está detrás de `GenerateRacePlan`, que simula lo que tarda (`racePlanLatency` en `initDependencies`, 1,5 s; cero en pruebas). «Mi propia carrera» guarda (`SaveOwnRace`) y genera.
- **GPX**: `GpxFileSource` (interfaz) con `FilePickerGpxFileSource` (real) y `FakeGpxFileSource` (pruebas). `GpxParser` (capa de datos) lee `trkpt`/`rtept`, calcula distancia (haversine) y desnivel solo si todos los puntos traen altura; si traen hora es una actividad; más de 10 MB, sin puntos o que no sea GPX → `gpxInvalid`. Cerrar el selector es `cancelled` y no muestra error.
- **Del onboarding** se leen el peso y el plan actual con `OnboardingAthleteDataSource` (capa de datos, vía `WatchOnboarding`).
- **Pro**: Freemium ve la vista previa del plan (sin hidratación ni nutrición) y no puede mover sesiones. «Hazte Pro» y «Reprogramar» abren el muro Pro (`requestPro`, ver [Pagos y suscripción](#pagos-y-suscripción)); al comprar, la pantalla se desbloquea sola (`WatchEntitlements`) y sigue donde iba. El simulador de objetivos lee Pro de `HasEntitlement` (`isPro`).
- Fallos: `GoalFailure` + `GoalFailureType`; la capa de datos lanza `GoalsException`. Textos en `goals_texts.dart` (`goalFailure`, `goalError`).
- Datos simulados documentados en `fake_goals_remote_data_source.dart`.

## Inicio

Feature `features/home/` (Penpot · «04 · Inicio», solo móvil: INI-002 e INI-004). Sustituye al Inicio provisional.

| Parte (Penpot) | Qué es | Datos |
|---|---|---|
| Barra superior (SD 11.7): chip del plan, tema, campana, calendario, avatar | `HomeTopBar` (en el contenedor) | `HomeBloc.header` |
| INI-004 Menú del avatar (Mi Perfil, Configuración, Cerrar sesión) | menú (`showElsaContextMenu`) | — |
| Fecha y saludo | sección | `AuthBloc` (sesión global) |
| Primeros pasos | sección | `GettingStartedBloc` (onboarding) |
| Cuenta regresiva, Hoy · entreno, Día de descanso, Define tu meta | sección | `HomeBloc.training` |
| Próximo evento (fila o «Quiero mi plan de carrera» si está en la ventana), Tu coach dice | sección | `HomeBloc.highlights` |
| Tus clubes y Retos (CLUB-021) | `ClubsHomeSection` (ver [Clubes](#clubes)) | `MyClubsBloc` |
| Feed social / Mi feed | `HomeFeedSliver` (ver [Feed social](#feed-social)) | `SocialFeedBloc` y `MyFeedBloc` |
| Cargando, Demora, Cuenta nueva, Con carrera en la ventana | variantes de estado | — |

- **Dominio**: `HomeHeader` (`PlanBadge`; el número de la campana ya no viene de Inicio: lo da `NotificationsBloc`, ver [Notificaciones](#notificaciones)), `TrainingSnapshot` (`ActiveGoal`, sesión de hoy, avance de la semana), `HomeHighlights` (`CommunityEvent`, mensaje del coach); `HomeFailure`.
- **Sin duplicar objetivos**: el entreno sale de los casos de uso de objetivos (`GetActiveGoal`, `GetWeekSessions`); el chip del plan y las tarjetas de Pro («Elige tu plan», pago en validación) salen de `EntitlementsBloc` (pagos). Inicio nunca importa `data/` de otro feature.
- **Casos de uso propios**: `GetTrainingSnapshot`, `GetHomeHighlights`.
- **`HomeBloc`** (`HomeStarted`, `HomeRefreshed`, `HomeSlowLoadDetected`): carga entreno y destacados a la vez, cada uno con su `HomeSectionStatus`. Si una parte falla, las demás se ven y sale «¿Problemas al cargar? Desliza para refrescar.». Si la carga pasa de `homeSlowAfter` (6 s; cero en pruebas) marca la demora. Al refrescar, lo que falla conserva lo que ya se veía.
- **Feed**: Inicio es un `CustomScrollView`; el feed carga aparte y su error no tumba lo demás. Deslizar para refrescar recarga Inicio, los clubes y los dos feeds; volver de otra pantalla solo recarga Inicio, para no perder el lugar en el feed.
- **Salir**: menú del avatar → diálogo → `AuthSignOutRequested` (caso de uso `SignOut`); la redirección lleva a `/login`.
- Al volver de una sesión, del plan de carrera o de la puerta del objetivo, Inicio se recarga. Además `HomeBloc` escucha `WatchSessionChanges`: si una sesión cambia desde Entreno, la tarjeta de hoy y el avance de la semana se actualizan sin recargar.

## Entrenamiento

Feature `features/training/` (Penpot · «05 · Entrenamiento», solo móvil: ENT-006 a ENT-016). Es la pestaña Entreno del contenedor (`TrainingTab`); los tableros de escritorio ENT-001 a ENT-005 se descartaron.

| Parte (Penpot) | Qué es | Datos |
|---|---|---|
| «Análisis · ENTRENO» y chips Hoy · Semana · Histórico · Nutrición · Bienestar | cabecera de `TrainingTab` (`ElsaChipTabs`) | sección en el contenedor |
| Carrusel: Rendimiento, Tu coach dice, Recuperación (con o sin dispositivo, «Completa tus métricas») | `ElsaCarousel` en Hoy | `TrainingTodayBloc.overview` |
| Plan de hoy / Día de descanso | tarjeta en Hoy → `/sesion` | `TodayOverview.todaySession` |
| Sin plan: «Aún no tienes un plan de entrenamiento activo» | `ElsaCtaCard` → muro Pro y puerta del objetivo | `TodayOverview.hasPlan` |
| Calendario de carga (SD 11.18), con la semana abierta por días | `ElsaLoadCalendar` | `TrainingTodayBloc.loadWeeks` |
| Volumen: Duración/Distancia/Carga, ‹ semana ›, «Esta semana», columnas con pista L a D | tarjeta en Semana | `TrainingWeekBloc.analysis.volume` |
| Balance de cargas con «¿Cómo funciona?» (hoja inferior SD 11.20) | tarjeta en Semana | `analysis.balance`, `balanceSeries` |
| Zonas de esfuerzo (FC / Potencia) con «Aviso de la gráfica» | tarjeta en Semana (`showElsaChartNotice`) | `analysis.zones` |
| Gestión del rendimiento 15d/30d/90d | tarjeta en Semana (`ElsaLineChart`) | `TrainingWeekBloc.trend` |
| Sin datos / sin plan en Semana | `ElsaScreenState` con «Generar mi plan» | `analysis.hasPlan` |

- **Dominio**: `PerformanceSnapshot` (`Readiness`, Fitness, Fatiga, Forma, ACWR con `AcwrBand`, ramp-up), `PerformancePoint`/`TrendRange`, `RecoveryStatus`/`RecoveryMetric`/`RecoveryEntry`, `WeekZones`, `WeekVolume` (columnas por día: hecho, planificado y no realizado; una sesión planeada de un día pasado cuenta como no realizada), `LoadWeek`, `TodayOverview`, `WeekAnalysis`; `TrainingFailure`. `RecoveryValidators`: sueño de 0 a 24 h (con coma o punto), FC en reposo de 25 a 120 ppm, HRV de 5 a 250 ms.
- **Sin duplicar objetivos**: el plan y las sesiones salen de los casos de uso de objetivos (`GetActiveGoal`, `GetSessionsBetween`, `WatchSessionChanges`); Entreno solo pide a su API rendimiento, coach, recuperación y zonas. Nunca importa `data/` de otro feature.
- **Casos de uso**: `GetTodayOverview`, `GetLoadCalendar` (4 semanas atrás, la actual y la siguiente; sin plan, solo la actual), `GetWeekAnalysis` (una semana futura no trae balance ni zonas), `GetPerformanceTrend`, `SaveRecoveryMetrics`.
- **Objetivos para Entreno**: `PlannedSession` tiene `name`, `distanceKm` y `mainZone`; el repositorio de objetivos da `getSessionsBetween`, `skipSession` y el flujo `sessionChanges` (cada vez que una sesión se marca, se deshace, se mueve o se omite). La semana de objetivos es de lunes a domingo. En `/sesion` una sesión planeada tiene «Marcar como hecha» y «Omitir sesión» (propuestos).
- **`TrainingTodayBloc`** (`TrainingTodayStarted`, `TrainingTodayRetried`, `TrainingCarouselPageChanged`, `TrainingLoadWeekToggled`, `TrainingRecoveryFieldChanged`, `TrainingRecoverySubmitted`, `TrainingRecoveryDismissed`) y **`TrainingWeekBloc`** (`TrainingWeekStarted`, `TrainingWeekRetried`, `TrainingWeekShifted`, `TrainingCurrentWeekRequested`, `TrainingVolumeMetricChanged`, `TrainingZonesSourceChanged`, `TrainingTrendRangeChanged`). Los dos se suscriben a `WatchSessionChanges` con un evento privado y cancelan la suscripción en `close()`: completar u omitir una sesión cambia Hoy, Semana e Inicio sin recargar (si esa recarga falla, se conserva lo que se veía). Semana permite ir hasta 4 semanas atrás.
- Carga con esqueletos; error con `ElsaScreenState` y «Reintentar». No usa temporizadores ni paquetes (no hay pantalla de sesión en curso, ni audio, ni vibración).

## Actividades e integraciones

Features `features/integrations/` y `features/live_tracking/` (Penpot · «06 · Actividades e integraciones», solo móvil). Se descartaron ACT-001 (escritorio), el tablero «Próximamente · sin uso en esta versión» de ACT-003 (espera decisión de producto) y ACT-009 (página web pública del seguimiento). Penpot no tiene historial de actividades, filtros, detalle, registro manual ni Health Connect: quedan pendientes.

| Tablero (Penpot) | Ruta / dónde | Bloc |
|---|---|---|
| ACT-003 Dispositivos: `Ítem de dispositivo (SD 11.14)` por proveedor (Desconectado, Sincronizando, Conectado, Error, Permiso denegado, Reconexión necesaria) | `/integraciones` | `DevicesBloc` |
| ACT-004 Vuelta de OAuth: éxito («STRAVA CONECTADO!») o error («ERROR DE CONEXION», cuenta ligada a otro perfil) | `/integraciones/vuelta` | `OAuthReturnBloc` |
| ACT-005 Envío al dispositivo: toasts «Enviado» / «Error de envío» y muro Pro | `/sesion` (objetivos) | `SessionDetailBloc` |
| ACT-006 Permiso de salud (Apple Health) | `/integraciones/salud` | `HealthPermissionBloc` |
| ACT-007 Compartir mi ubicación (sin elegir, consentimiento, falta el permiso, «Ya tienes un seguimiento activo») y ACT-008 Seguimiento activo (con envío fallido) | `/compartir-ubicacion` | `TrackingBloc` |

- **Entradas (propuestas)**: fila «Dispositivos» del grupo «Cuenta» en Editar perfil (`/perfil/editar`), «Conectar dispositivo» de Recuperación en Entreno y «Conectar →» de la card de ACT-007 llevan a `/integraciones`. «Compartir mi ubicación» está en «Plan de hoy» de Entreno (sesión planeada) y en `/sesion` para la sesión planeada de hoy.
- **Dominio de integraciones**: `IntegrationProvider` (Garmin, Strava, Polar, Wahoo, Hammerhead con OAuth; Apple Health con permiso del sistema), `IntegrationConnection` con `IntegrationStatus` (incluye `connecting` y `syncing`, de paso), `SyncedActivity`, `SyncResult`, `IntegrationFailure` (`accountLinkedElsewhere`, `cancelled`, `permissionDenied`, `syncFailed`, `loadFailed`, `saveFailed`). Casos de uso: `GetConnections`, `WatchConnections`, `ConnectIntegration`, `DisconnectIntegration`, `OpenIntegrationSettings` y `SyncIntegration`.
- **Sincronizar completa el plan**: `SyncIntegration` usa los casos de uso de objetivos (`GetSessionsBetween`, `MarkSessionDone`): cada actividad marca como hecha la primera sesión planeada del mismo día y deporte (una vez cada una). Objetivos emite `sessionChanges` y Hoy, Semana e Inicio cambian sin recargar. No importa `data/` de otro feature.
- **Actividades nuevas para otros features**: `WatchNewActivities` (`IntegrationsRepository.newActivities`) emite cada actividad que llega al sincronizar; hoy lo usa [Retos](#retos). `SyncedActivity` trae también desnivel (`elevationM`) y si fue bajo techo (`indoor`).
- **Datos de integraciones**: una fuente por responsabilidad, detrás de interfaces: `IntegrationsRemoteDataSource` (servidor: estados, vincular con el código OAuth, sincronizar, subir lo leído de salud), `ProviderAuthDataSource` (autorización en el navegador) y `HealthDataSource` (HealthKit). `IntegrationsRepositoryImpl` guarda la lista en memoria, emite cada cambio (también «Conectando» y «Sincronizando») y traduce `IntegrationException` a `IntegrationFailure`. La primera lectura de salud trae los últimos 30 días.
- **Flujo OAuth**: «Conectar», «Reconectar» o encender el interruptor → `DevicesBloc` autoriza y vincula → abre `/integraciones/vuelta`. Con éxito sincroniza y vuelve sola a Dispositivos con un aviso (propuesto); con error muestra «Reintentar» y «VOLVER AL PERFIL» (Inicio · Perfil). Cancelar el navegador no muestra nada.
- **Flujo de salud**: «Conectar» en Apple Health → ACT-006 → «Continuar» pide el permiso. Con permiso sincroniza y vuelve; si lo niega, vuelve con «Permiso denegado» y «Reconectar», que abre Ajustes y lo intenta otra vez.
- **Desconectar** (botón o interruptor) pide confirmación con `ElsaDialog` (texto propuesto).
- **Compartir mi ubicación**: `TrackingContact`, `TrackingRecipient` (con `failed`), `LiveTracking` (dura hasta terminar o 10 h), `TrackingSetup`, `TrackingFailure` (`alreadyActive`, `locationPermissionMissing`, `loadFailed`, `startFailed`, `stopFailed`). `TrackingValidators`: el otro número es opcional, celular colombiano de 10 dígitos que empieza por 3 (con espacios); hace falta al menos un destinatario. Casos de uso: `LoadTrackingSetup`, `StartTracking` (comprueba antes el permiso de ubicación en segundo plano), `StopTracking`, `OpenLocationSettings`. Fuentes: `LiveTrackingRemoteDataSource` (el servidor envía el enlace por WhatsApp) y `LocationDataSource`.
- **`TrackingBloc`**: patrón de formulario de acceso (`showErrors` tras «Aceptar» y errores derivados de los validadores). «Cerrar el primero» reemplaza el seguimiento activo; al volver de Ajustes con permiso empieza solo; al reabrir la pantalla con un seguimiento activo muestra ACT-008.
- **ACT-005**: enviar al dispositivo pide Pro (muro Pro, `ProFeature.sendToDevice`); al comprar se envía; con Pro, «Enviado» o «Error de envío».
- **Contacto y estatura**: `TrackingRepositoryImpl(profile:)` toma el contacto de emergencia y la estatura del perfil (fuente única); sin perfil, del servidor del seguimiento.

## Perfil, datos y zonas

Feature `features/profile/` (Penpot · «07 · Perfil, datos y zonas», solo móvil). Se descartó PER-001 (escritorio).

| Tablero (Penpot) | Ruta / dónde | Bloc |
|---|---|---|
| PER-004/005 Mi Perfil (con datos, Sin actividades, Sin Strava, Zonas con 90 días) | pestaña Perfil de `/inicio` (`ProfileTab`) | `ProfileBloc` (lo da `HomeShellPage`) |
| PER-006 Editar perfil (toasts «Cambios guardados» y «Tu plan puede necesitar ajuste») | `/perfil/editar` | `AccountBloc` |
| PER-007 Datos personales (Foto subiendo, Foto con error) | `/perfil/datos` | `PersonalDataBloc` |
| PER-012 Zonas de entrenamiento (Estimadas, Propias, Editar, Aviso de 90 días, Carrera y natación) | `/perfil/zonas` | `ZonesBloc` |
| PER-013 Disponibilidad semanal (En blanco, Fuera de rango) | `/perfil/disponibilidad` | `AvailabilityBloc` |
| PER-016 Nutrición | `/perfil/nutricion` | `NutritionBloc` |
| PER-014 Preferencias | `/perfil/preferencias` | `PreferencesBloc` |
| PER-015 Privacidad (Menor de 18) | `/perfil/privacidad` | `PrivacyBloc` |

- **Fuente única**: `Profile` (datos personales, medidas, preferencias, privacidad, disponibilidad y zonas). `ProfileRepository` guarda el perfil en memoria y publica cada cambio en `profileChanges`. Lo leen: onboarding (`BasicProfile` es una vista del perfil: `profile.basic` y `withBasic`), objetivos (peso del plan de carrera, `OnboardingAthleteDataSource`), Entreno (límites de «Zonas de esfuerzo» con las zonas de FC del perfil, `TrainingRepositoryImpl(heartRateZones:)` y `WeekZones.withBounds`), Inicio (nombre del saludo y del avatar, `watchPersonName`) y seguimiento (contacto y estatura).
- **Migración desde onboarding**: el perfil se carga en `OnboardingRepository.load` (lo dispara `OnboardingGateBloc` al cambiar la persona, con su nombre para cuentas nuevas). Los datos básicos que el onboarding guardaba en el equipo se suben una vez al perfil y se dejan de guardar en el progreso. `saveBasicProfile` guarda en el perfil. La redirección del onboarding no cambió.
- **Todo en métrico**: peso en kg y estatura en cm siempre (Colombia). Preferencias · km/millas solo cambia cómo se ven las distancias (`Units`, puro y probado).
- **Zonas** (`ZoneCalculator`, puro y probado, con enteros): potencia con Coggan sobre el FTP (Z1 < 55 %, Z2 56–75 %, Z3 76–90 %, Z4 91–105 %, Z5 106–120 %, Z6 > 120 %; con FTP 240 W da 132 · 180 · 216 · 252 · 288, como Penpot). Frecuencia cardiaca (propuesto) con Coggan sobre el umbral de FC: Z1 < 68 %, Z2 69–83 %, Z3 84–94 %, Z4 95–105 %, Z5 > 105 %. Redondeo: el comienzo de Z2 hacia arriba, cada final hacia abajo y cada zona empieza en el final anterior + 1. `ProfileValidators.zones` exige que sigan en orden, contiguas y con los extremos abiertos. Guardar las deja «Propias» (`SaveZones`); «Restablecer» vuelve al umbral estimado (`ResetZones`); las propias de más de 90 días piden revisión.
- **Formularios**: patrón de acceso (`showErrors` al guardar y errores derivados de `ProfileValidators`). Cada estado guarda el formulario inicial y el actual (`isDirty`); `ProfileFormScaffold` pregunta antes de salir con cambios (`ElsaUnsavedChangesScope`). Al guardar la página vuelve con `ProfileSaveOutcome` y Editar perfil muestra el aviso: zonas, disponibilidad, peso o estatura, fecha de nacimiento, sexo o nivel → «Tu plan puede necesitar ajuste».
- **Foto**: sin paquete de cámara. `ProfilePhotoSource` (interfaz) con `FakeProfilePhotoSource`, que responde «no disponible» (→ «Muy pronto»); los estados «Subiendo foto» y «Formato no soportado» se prueban con el simulado. Se ve el avatar con iniciales.
- **Cuenta (propuesto)**: grupo «Cuenta» en Editar perfil. «Cerrar sesión», «Desactivar cuenta» y «Eliminar cuenta» piden confirmación y pasan por los casos de uso de auth (`SignOut`, `DeactivateAccount`, `DeleteAccount`): la sesión cambia y la redirección lleva a `/login` o `/cuenta-desactivada`. «Términos y Privacidad» dice «Muy pronto» hasta tener la URL.
- **Tema**: `ElsaThemeToggle` en la `TitleBar` de cada pantalla del perfil (oscuro por defecto).

## Coach IA

Feature `features/coach/` (Penpot · «08 · Coach IA», solo móvil). Se descartaron COA-001 (escritorio, dos variantes), COA-011 (panel de uso del coach) y COA-012, 014, 015, 016 y 017 (capa Coach humano y pupilos, requerimiento 07), todos de escritorio.

| Tablero (Penpot) | Dónde | Tipo | Bloc |
|---|---|---|---|
| COA-003 Tu equipo (oscuro y claro) | pestaña Coach de `/inicio` (`CoachTab` → `CoachTeamView`) | sección | `CoachTeamBloc` |
| COA-004 Conversación (en curso, final, error y reenviar, rechazado, no disponible) | pestaña Coach (`CoachChatView`, con la navegación inferior) o `/coach/conversacion` | pantalla + variantes de estado | `CoachChatBloc` |
| COA-005 Selector de estilo (sin elegir, elegido) | tarjeta en el hilo | variante | `CoachChatBloc` |
| COA-006 Tarjeta de propuesta (pendiente, error, aplicada + toast) | tarjeta en el hilo | variante | `CoachChatBloc` |
| COA-007 Cupo agotado (Freemium, Pro) | tarjeta al final del hilo | variante | `CoachChatBloc` |
| COA-008 Borrar historial (confirmar, error) | diálogo desde el menú ⋯ | diálogo | `CoachChatBloc` |
| COA-010 Receta solo Pro | diálogo al pedir una receta sin Pro | diálogo | `CoachChatBloc` |

- **Sin IA en la app**: el modelo vive en el backend, detrás de `CoachRemoteDataSource`. No hay SDKs de IA, claves ni paquetes nuevos. `FakeCoachRemoteDataSource` simula el backend (ver la lista de mensajes de prueba en el archivo).
- **Contrato de la respuesta** (`sendMessage`): flujo de `CoachReplyChunkModel` en snake_case: `started {message_id, sent_at}` → `delta {text}` (varios) → opcional `suggestions {items}` → opcional `card {card: {type: proposal | session_summary | metrics | premium_required, …}}` → `done {quota: {used, limit, resets_at}}`. Los errores cortan el flujo con `CoachException`: `offline`, `rejected`, `interrupted` y `quota_exceeded` (con el cupo). Lo que se manda: `CoachSendRequestModel {agent_id, message_id, text, origin, premium, first_name, session}`. Reenviar usa el mismo `message_id`. Tipos desconocidos se ignoran.
- **Repositorio**: `CoachRepositoryImpl.send` convierte cada excepción del flujo en `CoachReplyFailed(CoachFailure)`; nada se escapa hacia arriba. El contexto (`ReadCoachContext`) se arma con los dominios de perfil (`ProfileRepository.current`) y plan (`HasEntitlement`, `GetSession`, `GetWeekSessions`): nombre, Pro y la sesión abierta, la de hoy o la siguiente planeada. El coach no importa capas de datos de otras features.
- **Bloc**: `CoachChatBloc` (solo eventos, estado único). El mensaje de la persona aparece al instante (`sending`); los trozos llegan como eventos privados `_ReplyChunkReceived`, `_ReplyCompleted` y `_ReplyFailed`, marcados con una generación para ignorar los de una respuesta cancelada. «Detener» y `close()` cancelan la suscripción (y avisan al backend). `CoachReplyPhase`: `waiting` (tres puntos), `streaming` e `idle`.
- **Propuestas**: nunca se aplican solas. «Confirmar» llama a `AcceptPlanProposal`, que usa el dominio de objetivos: suavizar y mover con `AdjustSession` (nuevo; mover **no** pide Pro cuando lo propone el coach) y descansar con `SkipSession`. Todos publican en `sessionChanges`, así que Hoy, Semana e Inicio se actualizan sin recargar.
- **Cupo**: 1 mensaje al día en Freemium y 15 en Pro (`Entitlements`); vuelve a medianoche. Con el cupo agotado no se puede enviar. «Quiero ser Pro» abre el muro Pro; al comprar, `CoachProUnlocked` sube el cupo sin recargar.
- **Validación**: `CoachValidators.message` (vacío o más de 1000 caracteres).
- **Chat**: lista que baja sola al último mensaje solo si la persona ya estaba abajo (o si acaba de enviar). Con el teclado abierto se oculta la navegación inferior (propuesto) y el campo queda sobre el teclado. Enviar se deshabilita sin texto válido, mientras responde o con el cupo agotado; mientras responde se ve «Detener» (propuesto). El aviso de salud (propuesto) es el primer elemento del hilo.
- **Entradas**: pestaña Coach; «Hablar con coach» de Inicio y de Entreno · Hoy abren la conversación con el coach dentro de la pestaña (`origin` home/training); `/sesion` (sesión omitida) abre `/coach/conversacion` con la sesión como contexto. El botón atrás del sistema en la conversación vuelve a «Tu equipo».

## Feed social

Feature `features/social/` (Penpot · «09 · Feed social», solo móvil).

| Tablero (Penpot) | Dónde | Bloc |
|---|---|---|
| FEED-002 Feed social (con datos, me gusta dado, Mi feed), FEED-003 y FEED-007 tarjetas | Inicio (`HomeFeedSliver`, `PostCard`) | `SocialFeedBloc`, `MyFeedBloc` |
| FEED-004 Cargando, error, sin seguidos, seguidos sin actividades | `PostListSliver` y `FeedEmptyState` | los mismos |
| FEED-011 Descubrir deportistas | `/deportistas` | `DiscoverBloc` |
| FEED-014 ¿Quién ve esta actividad? | `/publicacion/visibilidad` (devuelve `ActivityVisibility`) | estado local |
| Propuesto: detalle con comentarios | `/publicacion` | `PostDetailBloc` |
| Propuesto: perfil público | `/deportista` | `AthleteBloc` y `AthletePostsBloc` |
| Propuesto: compartir actividad o publicar texto | `/publicar` | `ComposePostBloc` |

- **Un solo dato por publicación**: `SocialRepositoryImpl` guarda en memoria lo último de cada publicación y persona, y publica cada cambio en `changes` (`SocialChange`: `PostChanged`, `PostAdded`, `PostRemoved`, `AthleteChanged`, `AthleteBlocked`, `AthleteUnblocked`, `CountsChanged`). Feed, detalle, perfil público, Descubrir y Mi Perfil lo escuchan: los conteos siempre coinciden.
- **Optimista**: me gusta, comentar, seguir, ocultar, borrar, bloquear y visibilidad se ven al instante y se revierten con un aviso si fallan. Si se toca varias veces seguidas (me gusta, seguir) gana lo último (`_sync`).
- **Listas con cursor** (`PostListBloc`, sellado, con tres subclases): 10 por página, sin repetidas ni cargas simultáneas. La página siguiente se pide cuando se construye el final de la lista. Si falla, queda «Reintentar» al final sin perder lo cargado. Refrescar vuelve al principio; una respuesta vieja se descarta (generación).
- **Acciones** (`PostActionsBloc`, único para toda la app): su aviso lo muestra `PostActionsListener` en `HomeShellPage`, así «Deshacer» se ve aunque el detalle ya se haya cerrado.
- **Qué sale en cada feed**: «Feed social» trae solo a quien sigo; lo mío va en «Mi feed». Un perfil «solo seguidores» muestra nombre, conteos y «Seguir» a todos; sus actividades, solo a quien lo sigue (propuesto).
- **Compartir**: `PreparePost` toma la sesión hecha del dominio de objetivos (`GetSession`) y la visibilidad inicial de Privacidad del perfil (`GetProfile`). Una sesión se comparte una sola vez. También acepta un logro (`PostSource.achievement`, hoy la meta de un reto): título y cifras ya puestos, una sola vez por id.
- **Confirmación**: dejar de seguir, bloquear, borrar publicación y borrar comentario, con diálogo; reportar, con una hoja de motivos. Ocultar no la pide: tiene «Deshacer».
- **Validación** (`SocialValidators`): título 80, texto 500 y comentario 500 caracteres, con el patrón de los formularios de acceso (`showErrors`).
- **Fotos**: `ElsaPostPhoto` con espacio reservado y error. Elegir una foto pasa por `PostPhotoSource`; hoy `UnavailablePostPhotoSource` (→ «Muy pronto»).

**Contrato del backend** (`SocialRemoteDataSource`, JSON en snake_case; las rutas son una propuesta):

| Para | Petición | Respuesta |
|---|---|---|
| Feed | `GET /feed?filter=all\|clubs\|cycling\|running&cursor=` | `{items, next_cursor, follows_anyone}` |
| Mis publicaciones / las de una persona | `GET /me/posts?cursor=` · `GET /athletes/{id}/posts?cursor=` | igual |
| Publicación | `GET /posts/{id}` · `DELETE` · `PATCH {visibility}` | publicación, o 404 si se borró o no la puedo ver |
| Publicar | `POST /posts {session_id?, achievement_id?, title, text, sport, figures, visibility}` | publicación; 409 si la sesión o el logro ya se compartieron |
| Me gusta | `PUT` / `DELETE /posts/{id}/like` (idempotentes) | — |
| Comentarios | `GET /posts/{id}/comments?cursor=` (del más antiguo al más nuevo) · `POST {text}` · `DELETE /comments/{id}` | `{items, next_cursor}` · comentario |
| Deportistas | `GET /athletes/suggested` · `GET /athletes?q=` · `GET /athletes/{id}` | con `is_following`, `visibility`, `following`, `followers` |
| Seguir | `PUT` / `DELETE /athletes/{id}/follow` (idempotentes) · `GET /me/social-counts` | `{following, followers}` |
| Moderación | `PUT` / `DELETE /posts/{id}/hidden` · `POST /posts/{id}/reports {reason}` · `PUT /athletes/{id}/block` | — |

El cursor es opaco para la app y debe ser estable (fecha + id de la última), para no repetir ni saltarse nada si entran publicaciones. El backend aplica la visibilidad («Seguidores», «Solo yo», perfil «solo seguidores») y los bloqueos en los dos sentidos; bloquear también deja de seguir.

## Clubes

Feature `features/clubs/` (Penpot · «10 · Clubes», solo móvil).

| Tablero (Penpot) | Dónde | Bloc |
|---|---|---|
| CLUB-021 Tus clubes y Retos (con clubes, sin club) | Inicio (`ClubsHomeSection`, antes del feed) | `MyClubsBloc` |
| CLUB-022 Mis clubes y sugeridos | pestaña Comunidad · Clubes (`ClubsTab`) | `MyClubsBloc` |
| CLUB-023 Club con chips Eventos, Retos, Chat y Destacados | `/club` | `ClubDetailBloc` |
| CLUB-024 Detalle del evento | `/evento` (ver [Eventos](#eventos)) | `EventDetailBloc` |
| CLUB-026 Unirse o solicitar entrada | `/club` de quien no es miembro | `ClubActionsBloc` |
| CLUB-027 Solicitudes y roles | `/club` de quien administra | `ClubDetailBloc` |
| CLUB-028 Único administrador | hoja al salir → `/club/miembros` | `ClubActionsBloc` |
| CLUB-029 Chat | `/club/chat` | `ClubChatBloc` |
| CLUB-030 Crear evento | `/evento/datos` con `clubId` (ver [Eventos](#eventos)) | `EventFormBloc` |
| CLUB-032 Nuevo destacado | `/club/publicar` | `ClubContentFormBloc` |
| CLUB-034 Participaciones y beneficio · CLUB-035 QR | `/club/beneficio` · `/club/beneficio/codigo` | `ClubBenefitBloc` |
| Retos del club (CLUB-031, RET-010 y RET-014) | ver [Retos](#retos) | — |
| Propuesto: buscar clubes | `/clubes` | `ClubSearchBloc` |
| Propuesto: crear y editar un club | `/club/datos` | `ClubFormBloc` |
| Propuesto: miembros y roles | `/club/miembros` | `ClubMembersBloc` |

- **Un solo dato por club**: `ClubsRepositoryImpl` (implementa `ClubsRepository` y `ClubContentRepository`) guarda lo último de cada club y publica cada cambio en `changes` (`ClubChange`). Inicio, Comunidad, la búsqueda, el detalle, los miembros y «Clubes» de Mi Perfil lo escuchan: no guardar conteos ni roles en otra parte. Las tres primeras y Mi Perfil comparten el `MyClubsBloc` del contenedor.
- **Optimista**: unirse, pedir o cancelar la entrada, salir, responder solicitudes, cambiar de rol, expulsar y confirmar asistencia se ven al instante y se revierten con un aviso si fallan. Mientras una acción va en camino, repetirla no hace nada. Crear, editar y eliminar un club sí esperan al servidor.
- **Acciones** (`ClubActionsBloc`, único para toda la app): su aviso lo muestra `ClubActionsListener` en `HomeShellPage`.
- **Listas con cursor**: búsqueda, miembros y destacados (`CursorPage`), de 10 en 10; si falla la página siguiente queda «Reintentar» al final (`ElsaLoadMore`). La búsqueda espera 350 ms y descarta respuestas viejas.
- **Límite del plan** (`Entitlements.freeClubs` = 5, de «15 · Staff y roles»; lo aplica `JoinClub` con `HasEntitlement`): cuentan los clubes y las solicitudes pendientes. Al pasarse se abre el muro Pro (`ProFeature.clubs`); al comprar, se vuelve a pedir la unión.
- **Validación** (`ClubValidators`, límites propuestos): nombre 3 a 60, descripción 300, lugar y ciudad 80, destacados y mensajes 500. Fechas escritas como en Penpot («DD/MM/AAAA, HH:MM» y «DD/MM/AAAA a DD/MM/AAAA») con la máscara `ElsaDigitsMask`.

**Permisos** (`ClubPermissions.can(club, ClubAction)`, función pura y probada; la interfaz no muestra lo que no se puede hacer y el backend debe aplicar lo mismo). Penpot solo define dos roles, Miembro y Administrador: no hay dueño ni moderador.

| Acción | No miembro, club público | No miembro, club privado | Miembro | Administrador |
|---|---|---|---|---|
| Ver eventos, retos, destacados y miembros | sí | no | sí | sí |
| Chat, confirmar asistencia, participar, beneficios, invitar | no | no | sí | sí |
| Salir | — | — | sí | sí, si no es el único |
| Editar, responder solicitudes, crear evento o reto, publicar destacado | no | no | no | sí |
| Cambiar roles | no | no | no | sí, menos dejar el club sin administrador |
| Expulsar | no | no | no | sí, a miembros (a otro administrador primero se le quita el rol) |
| Eliminar el club | no | no | no | solo si es el único administrador |

**Lo que comparten otros features**

- `core/domain/`: `CursorPage<T>` y `PersonRef` (salieron del feed social; los usan los dos).
- `ClubRef` (id, nombre, logo) para nombrar un club desde eventos, retos o chat.
- `ClubMessage` y `ClubParticipation` (`club_content.dart`) son la versión simple; la sección 16 (chat) las amplía, no crear otras paralelas. Los eventos del club ya salieron de aquí: son `Event` con `club` (sección 12, `features/events/`); el club los pide con `GetClubEvents` y los escucha con `WatchEvents`, y el beneficio cuenta los asistidos (`attended: true`). Los retos del club ya salieron de aquí: son `Challenge` con `club` (sección 11).
- Los roles de ELSA (staff, sección 15) van aparte de `ClubRole`.

**Contrato del backend** (`ClubsRemoteDataSource`, JSON en snake_case; las rutas son una propuesta):

| Para | Petición | Respuesta |
|---|---|---|
| Mis clubes y sugeridos | `GET /me/clubs` · `GET /clubs/suggested` | lista de clubes |
| Cupo del plan | `GET /me/club-memberships/count` | clubes más solicitudes pendientes |
| Buscar | `GET /clubs?q=&sport=&cursor=` | `{items, next_cursor}` |
| Club | `GET /clubs/{id}` | `{id, name, sport, visibility, description, city, logo_url, member_count, admin_count, standing, role, pending_requests, attended_events, benefits_available}`; 404 si ya no existe |
| Crear, editar, eliminar | `POST /clubs` · `PATCH` · `DELETE /clubs/{id}` | club; 409 `name_taken` |
| Entrar, cancelar la solicitud, salir | `PUT /clubs/{id}/membership` · `DELETE /clubs/{id}/join-request` · `DELETE /clubs/{id}/membership` | 402 `plan_limit` · 409 `sole_admin` |
| Miembros | `GET /clubs/{id}/members?q=&cursor=` · `PATCH {role}` · `DELETE /clubs/{id}/members/{person}` | `{items: [{person, role}], next_cursor}`; 409 `sole_admin` |
| Solicitudes | `GET /clubs/{id}/join-requests` · `POST …/{request}/answer {accept}` | `[{id, person}]` |
| Invitar | `POST /clubs/{id}/invitations` | enlace |
| Eventos | ver [Eventos](#eventos) | — |
| Destacados | `GET /clubs/{id}/highlights?cursor=` · `POST {kind, text, pinned, media_url}` | `{items, next_cursor}`, los fijados primero |
| Chat | `GET` y `POST /clubs/{id}/messages` | mensajes del más antiguo al más nuevo |
| Beneficio | `GET /clubs/{id}/participation` | eventos asistidos y beneficio con su estado |

Cualquier petición sin permiso responde 403 (`forbidden`). El backend calcula `standing`, `role` y los conteos para quien pregunta, y es quien aplica el límite del plan y la regla del único administrador: la app solo se adelanta.

## Retos

Feature `features/challenges/` (Penpot · «11 · Retos», solo móvil). Reúne los retos de ELSA y los de los clubes: hay una sola entidad `Challenge` (con `club` si es de uno) y un solo repositorio.

| Tablero (Penpot) | Dónde | Bloc |
|---|---|---|
| RET-007 Lista A y vacío por deporte, RET-008 Deporte y Ordenar | pestaña Comunidad · Retos (`ChallengesTab`) | `ChallengeListBloc` |
| RET-012 y RET-013 Detalle (sin unirse, unido, terminado, meta exigente) | `/reto` | `ChallengeDetailBloc` |
| RET-009 Ranking y clubes, RET-011 Reglas | pestañas de `/reto` | `ChallengeRankingBloc`, `ChallengeDetailBloc` |
| RET-010 y RET-014 Reto de un club | `/reto` (con barras y sin pestañas) | `ChallengeDetailBloc` |
| CLUB-031 Crear reto · propuesto: editar | `/reto/datos` | `ChallengeFormBloc` |
| Propuesto: celebración de la meta | hoja sobre cualquier pantalla | `ChallengeProgressBloc` |

Se descartaron los de escritorio (RET-001 y RET-003). Lo de la fila 8 (Club ELSA, módulo 18) queda fuera, menos lo que también aplica aquí: «Solo lectura…», «(tú)», los 10 primeros con Free y «¡Puedes ser el primero…».

- **Un solo dato por reto**: `ChallengesRepositoryImpl` guarda lo último de cada reto y publica cada cambio en `changes` (`ChallengeChange`: `ChallengeUpdated`, `ChallengeRankingChanged`, `ChallengeClubsChanged`). Lo escuchan la lista, el detalle, el club (`ClubDetailBloc`) e Inicio (`MyClubsBloc`): no guardar avances ni conteos en otra parte.
- **Optimista**: entrar y salir se ven al instante y se revierten con un aviso. Un segundo toque mientras va en camino no hace nada. Salir pide confirmación y avisa que se pierde lo acumulado. Crear, editar, cerrar e inscribir un club esperan al servidor.
- **El avance llega solo**: `ChallengeProgressBloc` vive mientras haya sesión. Escucha `WatchNewActivities` (integraciones) y `WatchSessionChanges` (objetivos), siempre por el dominio, y los lleva al repositorio. Si no se puede enviar, la actividad queda guardada en el teléfono (`ChallengesLocalDataSource`, por persona, con `flutter_secure_storage`) y sale con la siguiente carga o actividad, aunque se cierre la app. Lo que el servidor rechaza para siempre (403, 404, 409) se descarta para no frenar lo demás. El servidor devuelve los retos que cambiaron: detalle y ranking se actualizan sin recargar.
- **Celebración una sola vez**: sale cuando llega un reto cumplido con `celebrated: false` y se marca como vista al mostrarla (`MarkCelebrated`), también en el servidor (sin conexión, queda por enviar como las actividades). Si se cumplen varios, van en cola. Deshacer una sesión baja el avance, pero no la repite.
- **Compartir**: abre `/publicar` con un `PostAchievement`; la visibilidad inicial es la del perfil.
- **Mi Perfil**: «Retos» cuenta `GetMyChallenges` (todas las páginas de `view=mine`): en los que participé en el periodo y deporte elegidos. «Año» son los últimos 12 meses (propuesto). Ya no viene en las estadísticas del perfil.
- **Hora**: todas las reglas reciben `now`; los blocs y casos de uso lo toman de un reloj inyectable.

**Qué cuenta** (`ChallengeScoring`, puro; el backend debe aplicar lo mismo). (P) = de Penpot; lo demás es propuesto.

1. Solo el deporte del reto (P); rodillo y banda valen si `indoor_counts` (P).
2. Desde el día en que la persona se une, completo (P), o desde el inicio si entró antes. El primer y el último día cuentan enteros, según la hora local en que empezó la actividad. En un reto cerrado no cuenta lo posterior al cierre.
3. Cada meta suma en su unidad: horas, kilómetros, metros de desnivel o salidas. Una salida cuenta si llega a la distancia mínima (`min_km`).
4. El ranking ordena por lo acumulado en la unidad de la meta; las salidas, por sus kilómetros (P). Se sigue sumando después de cumplir.
5. Nada cuenta dos veces: ni la misma actividad, ni la misma salida traída por dos dispositivos (si se cruzan en el tiempo, vale la más larga), ni una sesión marcada a mano que una actividad sincronizada del mismo día y deporte ya cubre (una actividad cubre una sesión).
6. Una sesión marcada a mano suma con los datos del plan (sin desnivel).

**Ranking** (`ChallengeRanker`): más acumulado primero. Empate: quien llegó antes a la meta (P); luego, quien alcanzó antes ese valor; y si sigue igual, comparten puesto (1, 2, 2, 4). Con Freemium se ven los 10 primeros y mi puesto; con Pro, todo por páginas (`ProFeature.fullRanking`). Quien oculta su nombre sale como «Deportista».

**Estado** (`ChallengePeriod`): próximo, en curso, finalizado o cerrado antes de tiempo. **Ritmo** (`ChallengePace`): lo que falta entre los días que quedan. Es «muy exigente» con más de 100 km al día en bici, 20 corriendo, 2.000 m, 4 h o una salida al día (límites propuestos).

**Permisos** (`ChallengePermissions`, sobre `ClubPermissions`):

| Acción | Reto de ELSA | Reto de un club |
|---|---|---|
| Participar | cualquiera, si hay cupo y no terminó (también antes de empezar) | miembros |
| Salir | mientras no termine | igual |
| Crear, editar, cerrar | el equipo, en el back office | administradores del club, mientras no termine |
| Cambiar meta e inicio | — | solo antes de empezar; después, la descripción y alargar el final |
| Inscribir un club | quien administra ese club | — |

**Contrato del backend** (`ChallengesRemoteDataSource`, JSON en snake_case; las rutas son una propuesta):

| Para | Petición | Respuesta |
|---|---|---|
| Lista | `GET /challenges?view=&sports=&metrics=&sort=&cursor=` | `{items, next_cursor, sport_counts}` |
| En curso en los que participo | `GET /me/challenges/active` | lista de retos |
| De un club | `GET /clubs/{id}/challenges` · `POST {description, start, end, metric, goal}` | lista · reto |
| Reto | `GET /challenges/{id}` | `{id, metric, goal, min_km, sport, description, start, end, club, image_url, participants, capacity, closed_at, indoor_counts, celebrated, group_goal, group_progress, participation: {joined_at, value, score, reached_at}}` |
| Editar, cerrar | `PATCH /challenges/{id}` · `POST /challenges/{id}/close` | reto |
| Entrar y salir | `PUT` / `DELETE /challenges/{id}/participation` | el reto con mi avance al día; 409 `full` o `closed` |
| Ranking | `GET /challenges/{id}/ranking?cursor=` | `{items: [{position, score, person_id, person_name, person_photo_url, is_me}], next_cursor, me}` |
| Clubes inscritos | `GET /challenges/{id}/clubs` · `PUT /challenges/{id}/clubs/{club}` | `[{position, club, score}]` |
| Actividades | `PUT /me/challenge-activities/{id}` (idempotente) · `DELETE` | los retos que cambiaron |
| Celebración vista | `PUT /challenges/{id}/celebrated` | — |

Además de 409 responde 403 `forbidden` y 404 `not_found`. El cupo lo decide el servidor: la app solo se adelanta. Si el backend ya recibe las actividades de los proveedores, basta con que avise los retos que cambiaron.

## Eventos

Feature `features/events/` (Penpot · «12 · Eventos y salidas», solo móvil). Reúne las salidas de la comunidad, los eventos oficiales de ELSA y los de los clubes: hay una sola entidad `Event` (con `club` y `allied_clubs` si es de un club) y un solo repositorio. El antiguo `ClubEvent` de clubes desapareció.

| Tablero (Penpot) | Dónde | Bloc |
|---|---|---|
| EVT-002 y EVT-003 Mis eventos, Descubrir, filtros (Ubicación, Deporte, Fecha) y vacíos | Comunidad · Eventos (`EventsView`) y `/eventos` | `EventsBloc` |
| EVT-002 Pasados | `/eventos/pasados` | `EventsBloc` |
| EVT-010 Detalle (Info y Participantes, inscrita, espera, cancelado, sorteo) · CLUB-024 | `/evento` | `EventDetailBloc` |
| EVT-008 Pago (aprobado, en proceso, incompleto, rechazado) · EVT-011 Faltan datos | hojas sobre `/evento` | `EventActionsBloc` |
| EVT-005 Crear (Datos, Patrocinio, Invitar) · EVT-004 campos del staff · CLUB-030 · propuesto: editar | `/evento/datos` | `EventFormBloc` |
| EVT-014 Pagos · EVT-015 Inscribir asistente · EVT-016 Recordatorios | `/evento/gestion` | `EventManageBloc` |
| EVT-024 y EVT-025 Mis QRs y entrada | `/mis-qrs` y `/mis-qrs/entrada` (desde Mi Perfil) | `TicketsBloc` |
| EVT-026 Validar entradas | `/evento/validar` | `EventCheckInBloc` |
| «Próximo evento con tu comunidad» de Inicio | abre `/evento` | — |

Se descartaron los de escritorio (EVT-001, EVT-006, EVT-014, EVT-021 y EVT-028 en su versión de escritorio), los correos (EVT-017, EVT-023, EVT-029), la notificación push (EVT-018) y la feria (EVT-027 y EVT-028). La «agenda» se resolvió agrupando por mes (`ElsaMonthHeader`).

- **Un solo dato por evento**: `EventsRepositoryImpl` guarda lo último de cada evento y publica cada cambio en `changes` (`EventChange`). Lo escuchan la lista, el detalle, el club (`ClubDetailBloc`), el beneficio del club e Inicio: no guardar inscritos ni cupos en otra parte.
- **Optimista**: inscribirse, cancelar la inscripción y confirmar asistencia se ven al instante (`EventCapacity.joined` / `left`) y se revierten con un aviso. Con cupo lleno se entra a la lista de espera; al liberarse un cupo sube el primero (`EventCapacity.promote`). Cancelar pide confirmación. Pagar, crear, editar, cancelar el evento, invitar e inscribir asistentes esperan al servidor.
- **Acciones** (`EventActionsBloc`, único para toda la app, en `HomeShellPage`): su aviso y sus hojas (pago, faltan datos, Pro) los muestra `EventActionsListener`.
- **Inscribirse con datos**: `JoinEvent` y `PayEvent` leen el perfil (fuente única); si falta lo que pide EVT-011 responden `missingData` y se abre la hoja para completarlo.
- **Pago**: la pasarela (Wompi) la abre el backend; la app solo pregunta el resultado (`PaymentCheck`). Lo pagado y el QR llegan con el evento.
- **Sin conexión**: Mis QRs y la lista de la puerta quedan guardadas en el teléfono (`EventsLocalDataSource`, por persona, con `flutter_secure_storage`). Validar sin conexión marca la entrada y la envía al volver; al cambiar de cuenta se borra lo de la otra.
- **Límite del plan**: con Freemium, un evento propio por venir (`Entitlements.freeEvents`, en `SaveEvent` con `HasEntitlement`); el segundo abre el muro Pro y, al comprar, se guarda. Precio, descuento Pro, enlace externo y QR solo para el staff de ELSA («rol ELSA», `EventViewer.elsaStaff`).
- **Teléfono** (`EventDevice`): mapas, enlace externo, calendario, recordatorio, ciudad cercana, lector de QR, logo del patrocinador y compartir. Hoy `UnavailableEventDevice` responde `unavailable` y la app dice «Muy pronto».
- **Hora**: todo en UTC con `utc_offset_minutes` del lugar; si no es mi zona se muestra «En el lugar: h:mm (UTC−6)». Las reglas reciben `now`.

**Reglas** (`EventRules`, propuestas: Penpot no las fija; el backend debe aplicar las mismas):

| Regla | Valor |
|---|---|
| Sin hora de fin | dura 4 h |
| Inscribirse | hasta la fecha límite o, sin ella, hasta que empieza |
| Cancelar mi inscripción | hasta que empieza |
| Validar entradas | desde 2 h antes hasta que termina |
| Registrar como actividad | ya terminó, estaba inscrita y no lo registré |
| Repetir cada semana | máximo 12 salidas (la primera incluida) |
| Formulario (`EventValidators`) | nombre 80, descripción 1.000, 10 reglas, 5 patrocinadores; la fecha no puede ser pasada |

**Permisos** (`EventPermissions`):

| Acción | Quién |
|---|---|
| Editar | quien organiza, antes de que empiece |
| Cancelar el evento (con motivo) | quien organiza, antes de que termine |
| Pagos, recordatorios, inscribir o quitar asistentes | quien organiza o staff de ELSA |
| Validar entradas | quien organiza o es staff del evento (o de ELSA), con la puerta abierta |
| Ver participantes | todos, salvo que sean privados (entonces inscritos y quien organiza) |
| Crear | cualquiera para sí; para un club, quien puede crear eventos en él (`ClubPermissions`) |

**Contrato del backend** (`EventsRemoteDataSource`, JSON en snake_case; las rutas son una propuesta):

| Para | Petición | Respuesta |
|---|---|---|
| Quién soy | `GET /me/event-viewer` | `{elsa_staff}` |
| Lista | `GET /events?scope=mine\|discover\|past&cities=&sports=&from=&to=&sort=&cursor=` | `{items, next_cursor, sport_counts}` |
| Evento | `GET /events/{id}` | `{id, kind, name, sport, level, description, starts_at, ends_at, time_zone, utc_offset_minutes, place: {name, address, city}, distance_km, route_image_url, capacity, registered_count, waitlist_count, registration_deadline, is_private, participants_private, price, pro_discount, external_url, qr_entry, club, allied_clubs, organizer, role, rules, sponsors, raffle, cancelled, cancelled_reason, series_id, photos_url, my: {status, waitlist_position, attendance, ticket_id, activity_recorded}}` |
| De un club | `GET /clubs/{id}/events?attended=` | lista de eventos |
| Mis propios por venir | `GET /me/events/own/count` | número (límite Freemium) |
| Participantes | `GET /events/{id}/participants?cursor=` | `{items: [{person, status}], next_cursor}` |
| Inscribirse y cancelar | `PUT` / `DELETE /events/{id}/registration` | el evento al día (inscrita, en espera o solicitada); 409 `full` o `closed`, 422 `missing_data` |
| Confirmar asistencia | `PUT /events/{id}/attendance {attendance}` | evento |
| Pagar | `POST /events/{id}/payment` → URL de Wompi · `GET /events/{id}/payment` | `approved`, `processing`, `incomplete` o `declined` |
| Crear, editar, cancelar | `POST /events` · `PATCH /events/{id}` · `POST /events/{id}/cancel {reason}` | evento (o la serie si `repeat_weeks`); 402 `plan_limit` |
| Invitar | `POST /events/{id}/invitations {person_ids}` | — |
| Pagos | `GET /events/{id}/payments` | `{total, rows: [{person, amount, method, status}]}` |
| Inscribir y quitar asistente | `POST /events/{id}/attendees {name, document, email, method, courtesy}` · `DELETE /events/{id}/attendees/{person}` | — |
| Recordatorios | `GET /events/{id}/reminders` | `{sent, opened_percent, …}` |
| Mis QRs | `GET /me/tickets` | `[{ticket_id, event_id, event_name, code, starts_at, status, used_at}]` |
| Puerta | `GET /events/{id}/door` · `POST /events/{id}/check-ins {code}` (idempotente) | `{total, items: [{person, code, checked_in_at, voided}]}` · `{outcome, attendee, validated_by}` |
| Registrar como actividad | `PUT /events/{id}/activity` | evento |

Además responde 403 `forbidden` y 404 `not_found`. El cupo, la lista de espera, el pago y el límite del plan los decide el servidor: la app solo se adelanta. Los recordatorios (correo, push y WhatsApp) los envía el backend.

## Notificaciones

Feature `features/notifications/` (Penpot · «13 · Notificaciones», solo móvil). Se descartaron los dos tableros de escritorio de NOT-002.

| Tablero (Penpot) | Dónde | Bloc |
|---|---|---|
| NOT-001 Hoja de activación de push (Primera actividad, Mostrada, Error al activar) | hoja sobre Inicio (`showNotificationPermissionSheet`) y fila de Preferencias | `NotificationPermissionBloc` |
| NOT-005 Campana (con «9+») | `HomeTopBar` (`ElsaNotificationBell`) | `NotificationsBloc` (global) |
| NOT-005 Bandeja (Con avisos, Todas leídas; oscuro y claro) | hoja (`showNotificationsSheet`) | `NotificationsInboxBloc` |
| Propuesto: aviso dentro de la app al llegar una | `NotificationsListener` en `HomeShellPage` (`showElsaInAppNotice`) | `NotificationsBloc` |
| PER-014 Preferencias (casillas ampliadas y horario de silencio) | `/perfil/preferencias` | `PreferencesBloc` |

- **Una sola fuente**: `NotificationsRepositoryImpl` guarda lo último de cada notificación y el contador; publica `changes` (`NotificationChange`), `unreadCount`, `incoming` (llegó con la app abierta) y `opened` (tocada en el teléfono). La campana, la bandeja y el aviso parten de ahí. Al cambiar de cuenta se olvida lo de memoria y el contador vuelve a 0.
- **`NotificationsBloc`** (lazySingleton, lo da `ElsaApp`): contador, aviso al llegar, notificación tocada y la hoja de permiso. `NotificationsStarted` (al abrir Inicio) pide el contador, registra el teléfono si hay permiso y programa los recordatorios. Escucha las preferencias del perfil: al cambiarlas reprograma.
- **Optimista**: leer una, «Marcar todas», borrar (deslizar, con «Deshacer») y Aceptar / Rechazar se ven al instante y vuelven con un aviso si falla.
- **Acciones en línea** (`RunNotificationAction`): las hace el dominio del dueño, nunca `data/` de otro feature. Solicitud de un club → `GetClub` + `AnswerJoinRequest` (clubes); invitación a un evento → `GetEvent` + `JoinEvent` al aceptar, `DeclineEventInvite` al rechazar (eventos). Después se avisa al servidor de notificaciones (`recordAnswer`); si eso falla, la acción ya quedó hecha.
- **Destino** (`NotificationRouter`, puro y probado): tipo + datos → `NotificationDestination`. Presentación lo traduce a una ruta (`notificationRoute`). Si el servidor dice que el contenido ya no está (`target.available = false`) o el tipo de destino es desconocido, va a la sección de la categoría y avisa «Este contenido ya no está disponible». Un tipo desconocido se ignora.
- **Preferencias** (fuente: el perfil, `NotificationPrefs`): cada categoría apaga a la vez el push, el aviso dentro de la app y los recordatorios del teléfono; la insignia cuenta igual. Se leen con `WatchNotificationPrefs` y se guardan con `SaveNotificationPrefs` (por `UpdatePreferences`). El push lo filtra el backend con las mismas preferencias.
- **Horario de silencio** (propuesto, `NotificationRules`, puro y probado con reloj fijo): incluye el inicio y no el final; si cruza la medianoche va de noche a mañana; no se puede empezar y terminar a la misma hora (`QuietHoursValidator`). Dentro del silencio no sale el aviso y los recordatorios se corren al final del silencio.
- **Permiso** (NOT-001): la hoja sale una sola vez, con la primera actividad (sincronizada o sesión hecha, `WatchActivityDone`), si el permiso aún no se pidió (`PermissionOffer`, guardado por persona en `flutter_secure_storage`). Concedido → registra el teléfono y muestra «Notificaciones activadas»; negado → el aviso de error de Penpot. En Preferencias, una fila explica cómo activarlo; con el permiso negado lleva a «Abrir ajustes» («Muy pronto»).
- **Agrupar y edad** (`NotificationGrouping`, propuesto: Penpot no agrupa): Hoy, Ayer, Esta semana, Anteriores, por día de calendario; «Ahora», «hace 5 min», «hace 2 h», «hace 3 días» y la fecha pasada una semana.

**Inventario** (`NotificationType`; categoría → destino):

| Tipo | Categoría | Destino | Acción en línea |
|---|---|---|---|
| `postLiked`, `postCommented` | social | `/publicacion` (comentarios al frente si es un comentario) | — |
| `newFollower` | social | `/deportista` | — |
| `clubJoinRequest` | clubes | `/club` | Aceptar / Rechazar (administro) |
| `clubRequestAccepted`, `clubRoleChanged` | clubes | `/club` | — |
| `clubMessage` | clubes | `/club/chat` | — |
| `clubEventCreated` | clubes | `/evento` | — |
| `eventInvite` | eventos | `/evento` | Aceptar (me inscribe) / Rechazar |
| `eventRegistered`, `eventWaitlistPromoted`, `eventCancelled`, `eventReminder` | eventos | `/evento` | — |
| `challengeStarted`, `challengeEndingSoon`, `challengeGoalReached`, `clubChallengeCreated` | retos | `/reto` | — |
| `sessionToday` | entreno | `/sesion` | — |
| `coachMessage` | coach | `/coach/conversacion` | — |
| sin contenido | — | Inicio (social), Comunidad · Clubes, Retos o Eventos, Entreno o Coach | — |

**Contrato del backend** (`NotificationsRemoteDataSource`, JSON en snake_case con los enums por su nombre; las rutas son una propuesta):

| Para | Petición | Respuesta |
|---|---|---|
| Bandeja | `GET /me/notifications?cursor=` (10 por página, más nuevas primero) | `{items, next_cursor, unread_count}`; cada una `{id, type, created_at, read, actor: {id, name, photo_url}, others_count, club_name, event_at, admin, preview, target: {kind, id, name, available}, action: {kind, state, request_id}}` |
| Contador | `GET /me/notifications/unread-count` | número |
| Leer una / todas | `POST /me/notifications/{id}/read` · `POST /me/notifications/read-all` | — |
| Borrar y deshacer | `DELETE /me/notifications/{id}` · `POST /me/notifications/{id}/restore` | — |
| Acción respondida | `PUT /me/notifications/{id}/action {state}` | — (la acción la hace el feature dueño) |
| Registrar el teléfono | `PUT /me/devices {token, platform, time_zone, locale}` | — |
| Recordatorios | `GET /me/reminders` | `[{at, notification}]` |
| Rechazar invitación (eventos) | `DELETE /events/{id}/invitation` | — |
| Preferencias (perfil) | dentro de `preferences` | `notify_events`, `notify_clubs`, `notify_training_reminders`, `notify_social`, `notify_challenges`, `notify_coach`, `quiet_hours_enabled`, `quiet_hours_start`, `quiet_hours_end` (minutos desde las 0:00) |

El push lleva el mismo JSON de una notificación como datos. El backend debe aplicar las mismas preferencias y el mismo silencio (en la zona del teléfono) antes de enviar, y marcar `available: false` cuando el contenido ya no existe.

## Pagos y suscripción

Feature `features/billing/` (Penpot · «14 · Pagos y suscripción», solo móvil). Los tableros «claro» son el mismo diseño en tema claro; PAG-016 y PAG-018 no existen. Todo es **simulado**: no se agregó ningún paquete de pagos ni configuración nativa.

| Tablero (Penpot) | Dónde | Bloc |
|---|---|---|
| PAG-001 Chip y ventana de Pro (prueba, por terminar, por renovarse) y «Elige tu plan» en los últimos 3 días | chip de `HomeTopBar` (`openPlanChip`), hoja, `ProHomeCards` en Inicio | `EntitlementsBloc` (global) |
| PAG-002 Comparación Freemium y Pro (Freemium, prueba, Pro) | `/pro` (`ProPage`, `ElsaTierComparison`) | `MyPlanBloc` |
| PAG-003 Muro de la función (con compra, sin compra, «Empezar 14 días gratis») | hoja (`requestPro`) | `EntitlementsBloc` |
| PAG-004 Aviso de límite del coach (Freemium y Pro) | tarjeta del chat (coach) | `CoachChatBloc` |
| PAG-005 Canjear un código | `/mi-plan/canjear` | `RedeemGiftBloc` |
| PAG-006 Elige cómo continuar · PAG-007 Elige tu plan (con código) · PAG-008 ¿Con qué pagas? (tarjeta o Nequi) · PAG-009 Revisa y paga · PAG-010 Resultado · PAG-011 Dólares con Stripe · PAG-012 Extender la prueba | `/pro/compra` (asistente, `CheckoutPage`, `ElsaPlanGrid`) | `CheckoutBloc` |
| PAG-010 «Tu pago está en proceso» | aviso en Inicio (`ProHomeCards`) | `EntitlementsBloc` |
| PAG-013 Mi plan (todas sus variantes) · PAG-014 Cambiar de plan · PAG-015 ¿Cancelar la renovación? | `/mi-plan` (hoja y diálogo) | `MyPlanBloc` |
| PAG-017 Restaurar suscripción | `/mi-plan/restaurar` | `RestoreBloc` |
| Propuesto: fila «Mi plan» | Editar perfil · Cuenta | — |

- **Derechos de acceso** (`Entitlements`, `EntitlementRules.of(suscripción, fecha)`, puro y probado con reloj fijo): Pro sí o no y coach de nutrición (Pro, o Freemium los 2 primeros meses). Límites de PAG-002: 1 plan de entrenamiento, 1 carrera a la vez, 5 clubes, 1 evento propio por venir, 1 / 15 mensajes del coach, feedback a las 6 h en Freemium. La prueba y el periodo sin renovación que ya pasaron cuentan como terminados aunque el servidor no lo haya dicho; con renovación activa se sigue en Pro mientras el servidor confirma el cobro.
- **Una sola consulta**: `HasEntitlement` (`current`, `call(feature, used:)`, `limit`) y `WatchEntitlements` (stream). Los features no preguntan por planes: clubes (`JoinClub`), eventos (`SaveEvent`, `GetEventViewer`), retos (`GetChallengeRanking`), coach (`ReadCoachContext`), objetivos (`RacePlanBloc`, `SessionDetailBloc`; el simulador de objetivos lee `isPro`) e Inicio. Desaparecieron `SubscriptionTier`, `GetSubscriptionTier`, `StartPremium`, `GetHomeHeader`, `ClubLimits` y las hojas Premium.
- **`EntitlementsBloc`** (lazySingleton, lo da `ElsaApp`; arranca en `HomeShellPage`): suscripción, derechos, chip, «Elige tu plan» (con los planes del servidor), «verificando» y pago en validación. Escucha el repositorio: todo se desbloquea sin recargar.
- **Muro → compra → vuelta** (`requestPro(context, feature)`): abre PAG-003; «Quiero ser Pro» abre `/pro/compra` con la función y, al cerrar, devuelve si ya hay Pro para seguir donde iba (unirse al club, reprogramar, enviar al reloj, ver el ranking, más mensajes, guardar el evento). Con la prueba de 14 días disponible ofrece empezarla sin tarjeta; si ya es Pro y llegó al límite, solo «Entendido».
- **Verificando**: el servidor es la fuente de la verdad. Tras pagar, el asistente muestra «Verificando tu pago» hasta que llegan los derechos (`VerifyPurchase`).
- **Sin compras duplicadas**: botón ocupado, `PurchasePlan` / `PayExternally` / `RestorePurchases` ignoran una segunda llamada en curso (`busy`), no se cobra el mismo plan que ya renueva (`samePlan`) ni se compra con un pago único en validación.
- **Precios**: llegan formateados del servidor (`ProPlan.price`, `perMonth`, `DiscountQuote.priceToday`); la app nunca calcula precios.
- **Tarjeta**: el formulario de PAG-008 está dentro de la app porque así viene en Penpot. Los datos van solo a la pasarela (`ExternalPaymentsDataSource.tokenizeCard`) y vuelve un token; el estado del asistente los borra apenas responde y nada se guarda en el teléfono ni en el backend de ELSA.
- **Cancelar** (PAG-015) pide confirmación y dice hasta cuándo sigue Pro (`myPlanCancelMessage`). **Restaurar** (PAG-017) dice «Listo», «No encontramos compras» o el error.
- **Avisos**: los del plan (`proTrialEnding`, `proPaymentConfirmed`, `proRenewalFailed`, categoría `account`) van por Notificaciones, llevan a «Mi plan» (`OpenMyPlan`) y no se pueden apagar.
- **Pago de eventos**: sale del dominio de eventos (`PayEvent`, Wompi lo abre el backend). Solo `approved` inscribe; en proceso o rechazado queda en `MyRegistration.payment` (`EventPaymentState`) y el evento lo muestra (`eventPaymentPendingNotice` / `eventPaymentFailedNotice`, propuestos).

**Tienda frente a pagos externos**: hoy se vende fuera de las tiendas (Wompi en pesos con tarjeta y Nequi; Stripe en dólares, PAG-011). Las tiendas solo se usan para **restaurar** (`StorePurchasesDataSource`). Antes de publicar hay que decidir con Pablo y con legal si Pro se vende dentro de la app en iOS y Android: Apple y Google pueden exigir su sistema de compras para suscripciones digitales. Si se usan las tiendas: paquete `in_app_purchase` (o RevenueCat), productos y grupo de suscripción en App Store Connect y Google Play Console, capacidad «In-App Purchase» en Xcode, cuenta de servicio de Play y notificaciones del servidor (App Store Server Notifications, Real-time developer notifications). Para Wompi y Stripe no hace falta paquete: el backend abre la pasarela y la app abre la página (con `url_launcher` cuando se decida).

**Contrato del backend** (`BillingRemoteDataSource`, JSON en snake_case con los enums por su nombre; las rutas son una propuesta):

| Para | Petición | Respuesta |
|---|---|---|
| Suscripción | `GET /me/subscription` | `{status, registered_at, plan, ends_at, renews, next_charge_at, next_charge_price, method, scheduled_plan, queued, trial_days_used, trial_days_total, trial_extended, extension, trial_available, pending_plan}` |
| Planes | `GET /billing/plans` | `{plans: [{id, period, price, days, per_month}], gateway: wompi \| stripe, from_per_month}` |
| Código de descuento | `POST /billing/quote {code, plan_id}` | `{code, plan_id, price_today, free}` o `invalid_code` |
| Contratos | `GET /billing/contracts` | `{regulation_url, data_policy_url, processor}` |
| Inscribir medio | `POST /me/payment-methods {token, kind, label}` | `{id, kind, label}` |
| Comprar | `POST /me/subscription/purchase {plan_id, mode, method_id, code}` | `active`, `queued`, `validating`, `declined` o `cancelled` (`price_changed`, `busy`, `same_plan`) |
| Pago en dólares | `POST /me/subscription/external {reference}` | igual que comprar |
| Prueba de 14 días | `POST /me/subscription/trial` | — |
| Cambiar de plan · cancelar | `PUT /me/subscription/plan {plan_id}` · `DELETE /me/subscription/renewal` | — |
| Restaurar | `POST /me/subscription/restore {receipts}` | `restored` (bool) |
| Regalo | `POST /me/gifts/redeem {code}` | `{until}` o `gift_invalid` / `gift_used` |

El servidor decide los derechos, los precios y los límites; la app solo se adelanta con `EntitlementRules`. Debe mandar los avisos del plan como notificaciones `account`.

**Simulador** (`FakeBillingRemoteDataSource`, 600 ms; fechas relativas a hoy; casos en el archivo): `BillingScenario` con Freemium, cuenta nueva, prueba (5 días, 3 días, regalo vencido, extendida, de 14 días y disponible), Pro mensual y anual, renueva pronto, termina pronto, cambio programado, en cola pagado y de regalo, periodo de gracia, vencida, pago en validación y dólares. En la app parte en prueba con 5 días y el pago en validación se confirma a los 30 s. Tarjetas: aprobada `4242 4242 4242 4242`, rechazada `4000 0000 0000 0002`, pendiente `4000 0000 0000 9995` (rechazada al suscribirse; en validación como pago único), cancelada `4000 0000 0000 0069`. Nequi: aprobado `300 123 4567`, rechazado `300 000 0002`, pendiente `300 000 0003`. Códigos: `NAIRO3M` (descuento), `ELSA100` (gratis), regalo `ELSAFERIA`, vencido `VERANO25`. Banderas `failLoads`, `failContracts`, `failSaves`, `failRestore`, `priceChangeOnExtend`, `offline`; `FakeExternalPayments(failGateway, closeCheckout)` y `FakeStorePurchases(receipts, fail)` (`store_pro_annual` restaura Pro anual).

## Club ELSA

Feature `features/club_elsa/` (Penpot · «18 · Club ELSA», solo móvil: rótulos 1 a 11; los tableros de escritorio y del back office solo se usaron para sacar las reglas). Todo es **simulado** (`FakeClubElsaRemoteDataSource`).

| Tablero (Penpot) | Dónde | Bloc |
|---|---|---|
| CLB-011 Club ELSA (saldo, nivel, beneficios, aviso de vencimiento) | pestaña Club ELSA (`ClubElsaTab`) y tarjeta en Mi Perfil (`ClubElsaSummaryCard`) | `ClubBalanceBloc` (global) |
| CLB-012 Historial y «Por vencer» · saldos por marca | `/club-elsa/puntos` (`ClubPointsArgs(expiring:)`) · `/club-elsa/marcas` | `PointsHistoryBloc` |
| CLB-013 Ranking (Pro completo, Freemium top 3 + muro) | `/club-elsa/ranking` | `ClubRankingBloc` |
| CLB-014 Puntos que dejaste de ganar | `/club-elsa/puntos-perdidos` | `MissedPointsBloc` |
| CLB-017 a CLB-019 Beneficios del nivel, salida gratis y bono de carrera | `/club-elsa/beneficios` · `/club-elsa/bono` | `LevelBenefitsBloc` · `RaceBonusBloc` |
| CLB-022 Invitar amigos y mis referidos | `/club-elsa/referidos` | `ReferralsBloc` |
| Tienda, producto, carrito, resultado del pago | `/tienda` · `/tienda/producto` (`ProductArgs`) · `/tienda/carrito` | `StoreCatalogBloc` · `ProductBloc` · `CartBloc` |
| Mis pedidos, pedido y devolución | `/tienda/pedidos` · `/tienda/pedido` (`OrderArgs`) · `/tienda/pedido/devolucion` | `OrdersBloc` · `OrderBloc` |

- **Navegación**: la barra inferior pasa de 5 a 6 destinos (Club ELSA antes de Perfil, icono medalla). Mi Perfil tiene una tarjeta de resumen que abre la pestaña. La tarjeta en Inicio se descartó: empujaba el feed fuera de la vista.
- **El backend decide los puntos**: la app nunca suma ni descuenta. Cuando otro feature avisa algo que puede dar puntos, `ClubBalanceBloc` llama a `SyncClubBalance((fuente, id))` y el servidor devuelve el saldo. Las fuentes son: sesión hecha (`WatchSessionChanges`), actividad nueva (`WatchNewActivities`), reto cumplido (`WatchChallenges`) y asistencia a un evento (`EventUpdated` con `checkedInAt`). Cada aviso se envía una sola vez por apertura, y el servidor tampoco suma dos veces.
- **Reglas puras** (`domain/services/club_elsa_rules.dart`, probadas con reloj fijo): sirven para explicar y previsualizar; el servidor aplica las mismas.
  - **Puntos**: vencen a los 18 meses (los de marca, a los 12); el aviso sale 7 días antes. Al canjear se usan primero los de la marca y luego el lote que vence antes (FEFO).
  - **Niveles**: por puntos de nivel acumulados, que no vencen. Nivel 2 desde 1.000, nivel 3 desde 10.000 y nivel 4 desde 20.000.
  - **Canje**: desde el nivel 2 y desde 1.000 puntos. 1 punto vale $ 10. Tope del 40 % por producto (o el margen en productos propios) y por compra: $ 200.000 en Pro y $ 20.000 en Freemium. Descuento de nivel del 10, 20 o 30 %.
  - **Pedidos**: los puntos quedan reservados 30 minutos mientras se paga. Se puede devolver hasta 5 días después de la entrega. Al devolver, los puntos vuelven a su lote salvo los de lotes vencidos.
  - **Beneficios**: bono de carrera desde el nivel 3, uno cada 6 meses, por 10.000 puntos (20.000 en nivel 4, propuesto). Salida gratis desde el nivel 2, una cada 3 meses.
  - **Puntos que dejaste de ganar**: retos mensuales en los que estaba inscrito y no cumplió. El total sale de sumar las filas y el mes se calcula el día 1 del siguiente.
- **Freemium y Pro**: se resuelve con `HasEntitlement` / `WatchEntitlements`, a través de `ClubPlan`. Hay dos `ProFeature`: `clubBenefits` (nuevo) y `fullRanking`. Lo bloqueado abre `requestPro`.
- **Compra**:
  - El carrito vive en el servidor (y en el simulador); `CartBloc` solo lo muestra.
  - La vista previa sale de `PreviewPoints` (función pura).
  - Al pagar, `QuoteCart` pide el precio al servidor. Si el dinero no coincide con lo mostrado, se muestra el precio nuevo y hay que confirmar otra vez.
  - Si coincide, `CheckoutCart` sigue estos pasos:
    1. `placeOrder` crea el pedido y reserva los puntos;
    2. paga el dinero con `PayOrderExternally` (billing, Wompi por el backend);
    3. `confirmPayment` confirma el pago.
  - Solo el pago aprobado descuenta los puntos. Si está en proceso, el pedido queda pendiente. Si se rechaza o se cancela, los puntos vuelven.
  - Si se cierra la pasarela, el pedido queda «por pagar» y se puede pagar o cancelar desde `/tienda/pedido`.
  - No hay pagos ni canjes duplicados: los casos de uso ignoran una segunda llamada mientras la primera está en curso (`busy`) y el botón queda ocupado.
- **Confirmaciones**: pagar (hoja), vaciar el carrito, cancelar el pedido, pedir la devolución y canjear el bono (diálogos).
- **Referidos**: el código es el de la cuenta (`GetMyReferralCode` de auth, `LAURA7Q` en el simulador). Se comparte con `ReferralShare`; hoy es `UnavailableReferralShare` y la app copia el enlace.
- **Avisos** por Notificaciones (categoría `account`): `clubPointsExpiring` → `/club-elsa/puntos` en «Por vencer»; `clubLevelUp` → beneficios; `clubOrderShipped` y `clubReturnApproved` → el pedido. Además, al subir de nivel se muestra un aviso dentro de la app (`ClubElsaListener`).
- **Estado**: el cambio de saldo, carrito o pedido pasa por `ClubElsaChange` (`ClubBalanceChanged`, `ClubCartChanged`, `ClubOrderUpdated`), que publica el repositorio. No hay que guardar saldos en otra parte.
- **DI**: el simulador, el repositorio, los casos de uso y `ClubBalanceBloc` son lazySingleton; los blocs de pantalla son factory. El reloj llega con `ClubClock`.

**Contrato del backend** (`ClubElsaRemoteDataSource`, JSON en snake_case; rutas propuestas; errores `offline`, `not_found`, `not_eligible`, `insufficient_points`, `store_disabled`, `out_of_stock`, `quota_exhausted`, `already_claimed`, `return_window_closed`, `price_changed`):

| Para | Petición | Respuesta |
|---|---|---|
| Saldo | `GET /me/club/balance` | `{spendable, level_points, lots: [{id, points, expires_at, brand}], store_enabled, updated_at}` |
| Avisar algo que da puntos | `POST /me/club/sync {source, id}` (`session`, `activity`, `challenge`, `event`) | saldo (idempotente) |
| Movimientos | `GET /me/club/movements?filter&cursor` | página de `{id, kind, points, title, detail, at}` |
| Ranking | `GET /club/ranking?cursor` | `{entries, me, next_cursor}` (Freemium: el servidor puede limitar) |
| Puntos perdidos | `GET /me/club/missed?month` | `{month, closed, challenges: [{title, points, reached, …}]}` |
| Salida gratis · bono | `GET/POST /me/club/free-ride` · `GET /me/club/race-bonus`, `POST /me/club/race-bonus {race_id}` | `{available_until, code}` · `{amount, cost, races, sold_out, last_issued}` |
| Referidos | `GET /me/club/referrals` | `{code, rewards, referrals}` |
| Catálogo · producto | `GET /store/products?category` · `GET /store/products/{id}` | precios por plan y nivel, margen, tallas, stock, marca |
| Carrito | `GET/POST/DELETE /me/cart` (`{product_id, size}`, `/lines/{id}`) | `{lines}` |
| Cotizar | `POST /me/cart/quote {use_points}` | `{subtotal, points_cap, points_used, brand_points_used, money, blocked}` |
| Crear pedido | `POST /me/orders {use_points, expected_money}` | pedido `awaiting_payment` con `reference` para Wompi y `reserved_until` |
| Confirmar pago · cancelar | `POST /me/orders/{id}/confirm` · `POST /me/orders/{id}/cancel` | pedido |
| Pedidos | `GET /me/orders` · `GET /me/orders/{id}` | pedidos con estado, líneas y fechas |
| Devolución | `POST /me/orders/{id}/return {reason, detail}` | pedido `return_requested` |

**Back office** (sección 18 de escritorio, no se hace en la app). Debe dejar configurar:
- la tabla de puntos por fuente, con la versión de la configuración;
- niveles, beneficios y descuentos;
- topes y vencimientos;
- activar la tienda (`store_enabled`);
- el catálogo, con precios por plan, margen, tallas, stock y marca;
- el cupo mensual de bonos y salidas;
- los premios por referido según el plan;
- revisar y aprobar devoluciones;
- marcar los pedidos como enviados o entregados.

Además, debe mandar los avisos del Club como notificaciones.

## Errores

- `Failure` (base) → cada feature define el suyo (p. ej. `AuthFailure` con `AuthFailureType`).
- `Result<T>` = `Ok<T>(value)` | `Err<T>(failure)`; se consume con `switch` o `fold`.
- La capa de datos lanza excepciones propias (`AuthException(code)`); el repositorio las traduce a `Failure`.
- Presentación traduce `Failure` y `ValidationError` a textos con extensiones sobre `AppStrings` (p. ej. `auth_messages.dart`). Un fallo `cancelled` (la persona cerró el navegador) no muestra error.

## Tema y componentes

- Oscuro por defecto; el claro solo con el botón de tema (`ElsaThemeToggle`).
- Acceso: `context.elsaColors.textBrand`, `context.elsaText.titleSection`, tokens `ElsaSpace`, `ElsaRadius`, `ElsaSize`, `ElsaMotion`…
- Componentes con prefijo `Elsa` desde `core/widgets/widgets.dart` (botones, campos, checkbox, chips, avisos, hojas, navegación, tarjetas, progreso, estados…). `ElsaPressable` da hover, presionado, foco y deshabilitado comunes.
- Componentes de objetivos: `ElsaToast` admite acción (`actionLabel`/`onAction`, SD 11.30 «acción en el aviso»: botón `text` debajo); `ElsaSessionProfile` (SD 11.18, hueco del gráfico de un bloque de sesión). Propuestos: `ElsaElevationProfile` (altimetría de una ruta dibujada a partir del GPX) y `ElsaTimeField` (HH:MM con máscara). `ElsaListRow` recorta etiqueta y valor con «…» (el valor, hasta el 60 % del ancho).
- Componentes propuestos (no están en Penpot, pendientes de diseño): `ElsaRulerPicker`, selector numérico con regla deslizable, «−» y «+», vibración en cada paso y semántica de control deslizante; lo usan peso y estatura (`WeightHeightFields`). `ElsaWheelDatePicker`, fecha con tres ruedas (día · mes · año) que ajusta los días al mes y respeta los límites; lo usa la fecha de nacimiento (`BirthDatePicker`, con la edad debajo).
- Componentes de Inicio: `ElsaAppTopBar` (barra superior compuesta, SD 11.7), `ElsaPlanChip` («Chip del plan»), `ElsaNotificationBell` («Campana» con «Contador»; más de 9 → «9+»), `ElsaContextMenu` + `showElsaContextMenu` («Menú contextual», INI-004) y `ElsaMediaRow` (fila con miniatura de 72 y flecha; sin miniatura, la fila de «Actividades planeadas»). Propuesto: `ElsaRefresh` (deslizar para refrescar con los colores del tema).
- Componentes de Entreno: `ElsaLoadCalendar` («Calendario de carga», SD 11.18), `ElsaTrackColumns` («Columnas con pista · Lun a Dom», SD 11.18, apiladas: realizado, planificado y no realizado, con leyenda), `ElsaChartNotice` + `showElsaChartNotice` («Aviso de la gráfica», SD 11.18) y `ElsaPageIndicator` con `onSelected` (dots que se tocan). Propuestos: `ElsaLineChart` (gráfica de líneas con las reglas de `ChartCard`, eje secundario para ACWR), `ElsaCarousel` (tarjetas que se deslizan con el alto de la visible), `ElsaReadinessScale` (escala de 4 tramos del estado del día), `ElsaWeekSwitcher` (‹ semana ›) y `ElsaChipTabs` (fila de chips que cambia de sección).
- Componentes de integraciones: `ElsaDeviceItem` + `ElsaDeviceAction` (`Ítem de dispositivo (SD 11.14)`), `ElsaPageScaffold` (TitleBar SD 11.8 + `CTA fijo inferior (SD 8.2)`; `GoalsPageScaffold` es ahora un alias), `ElsaScreenState` con segunda acción (`secondaryLabel`/`onSecondary`, ACT-004) y `ElsaInfoCard` con `body` opcional (`Card informativa (SD 11.10)` de ACT-007).
- Componentes del perfil: `ElsaZoneList` + `ElsaZoneItem` («Mis zonas (SD 11.18)», con campo opcional por zona) y el token `color.data.zone.6` (propuesto: Penpot define cinco colores de zona; es un tono más intenso de la 5). Propuestos: `ElsaSelectField` (campo con hoja de opciones) y `ElsaUnsavedChangesScope` (diálogo «¿Salir sin guardar?»). `ElsaAvatar.small`/`.large` (24 y 84). `ElsaMetric` deja que el label baje de línea en columnas estrechas.
- Componentes del coach (`elsa_coach.dart`, `elsa_chat.dart`): `ElsaAgentRow` (COA-003), `ElsaChatOptionCard` + `ElsaChatOption` (COA-005, con `ElsaSelectableCard`), `ElsaProposalCard` + `ElsaProposalState` (COA-006), `ElsaQuotaCard` (COA-007) y `ElsaChatInput` (`Campo (SD 11.2)` con PaperPlaneTilt). Propuestos: «Detener» en `ElsaChatInput` (icono `ElsaIcons.stop`), `ElsaChatSuggestions` (respuestas rápidas con `ElsaChip`), `ElsaChatDataCard` + `ElsaDataRow` (resumen de sesión o métricas) y `ElsaRichText` (negrita `**…**`, viñetas «- » y saltos de línea, sin paquetes; lo usa `ElsaChatBubble`). `ElsaTypingIndicator` queda quieto con movimiento reducido.
- Componentes del feed (`elsa_social.dart`): `ElsaActivityCard` + `ElsaAuthorHeader`, `ElsaActivityPanel` (mapa o frecuencia cardiaca, que en Penpot son un hueco con icono), `ElsaReactionBar`, `ElsaPersonPhoto`, `ElsaAthleteRow` y `ElsaFollowButton` (FEED-011). Propuestos: `ElsaPostPhoto`, `ElsaCommentTile` y `ElsaListFooter`. Ampliados: `ElsaButtonVariant.textBrand`, `icon` en `ElsaScreenState`, `minHeight` en `ElsaSelectableCard` y `trailing` en `ElsaPageScaffold`.
- Componentes de clubes (`elsa_club.dart`): `ElsaClubLogo`, `ElsaClubHeader` (CLUB-023), `ElsaClubTile` (CLUB-021), `ElsaRequestsCard` + `ElsaRequestRow` (CLUB-027), `ElsaHighlightCard` (texto, foto y ruta, CLUB-023), `ElsaFactLine` (CLUB-024) y `ElsaCodePanel` (hueco del QR, CLUB-035). `ElsaDigitsMask` (`elsa_digits_mask.dart`) pone solo las separaciones de fecha y hora. Ampliados: `ElsaMediaListItem` (`detail`, `titleMaxLines`), `ElsaAvatarStack` (`total`), `ElsaProgressBar` (`muted`), `ElsaChatBubble.person`, `ElsaCtaCard` (`actionLabel` opcional) y `ElsaLoadMore` (antes privado del feed). Los miembros usan `ElsaAthleteRow` y el beneficio, `ElsaCtaCard`.
- Componentes de retos (`elsa_challenge.dart`): `ElsaPaceLine` («Ritmo y señal», RET-013), `ElsaStatusBox` («Participando», RET-013) y `ElsaRankingRow` (RET-009, con la fila propia sobre `bg.selected`). Propuesto: `ElsaCelebration` (anillo, trofeo y destellos dibujados a mano, sin paquetes; con movimiento reducido sale quieto). Ampliado: `ElsaListRow` (`maxLines`, para las reglas).
- Componentes de notificaciones (`elsa_notification.dart`): `ElsaSheetHeader` y `ElsaHeaderSheet` (cabecera e «Hoja inferior (SD 11.20)» de NOT-001 y NOT-005), `ElsaNotificationItem` + `ElsaNotificationActions` («Ítem de la bandeja», NOT-005). Propuestos: `ElsaGroupHeader` (Hoy, Ayer…), `ElsaSwipeToDelete` (deslizar para borrar, con acción de accesibilidad «Borrar»), `ElsaInAppNotice` + `showElsaInAppNotice` (aviso arriba al llegar una, se va solo; respeta `ElsaMotion.reduce`). El número de `ElsaNotificationBell` cambia con una escala corta.
- Componentes de pagos (`elsa_pro.dart`): `ElsaTierComparison` + `ElsaTierRow` (tabla Freemium · Pro de PAG-002 y PAG-003, con nota bajo Freemium) y `ElsaPlanGrid` (planes de dos en dos de PAG-007, con `ElsaPlanOption`). Sin animaciones propias. En la galería, sección «Pagos».
- Si un diseño necesita algo que no existe, se crea en `core/widgets` (documentado con su nombre en Penpot) y se muestra en la galería `/sistema-de-diseno`.
- Componentes del Club ELSA ([`elsa_club_elsa.dart`](../lib/core/widgets/elsa_club_elsa.dart), CLB-011 a CLB-022, en la galería): `ElsaPointsBalanceCard`, `ElsaLevelProgress`, `ElsaPointsMovementRow`, `ElsaExpiringLotNotice`, `ElsaBrandBalanceRow`, `ElsaPointsPrice`, `ElsaProductCard`, `ElsaCartSummary` + `ElsaSummaryLine`, `ElsaOrderStatus` + `ElsaOrderStep`, `ElsaReferralCard`, `ElsaBenefitRow` y `ElsaCouponCode` (propuesto: código con «Copiar»). Iconos nuevos: clock, coins, copy, crown, gift, hourglass, package, receipt, shoppingCart, storefront, tag, ticket y truck.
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
| Unitarias de dominio | validadores, redirección, zonas y unidades | `auth_validators_test.dart`, `auth_redirect_test.dart`, `profile_domain_test.dart` |
| Unitarias de bloc | transiciones de estado con el repositorio real + fuentes simuladas | `auth_bloc_test.dart` |
| Unitarias de datos | Cognito con `MockClient` de `http/testing.dart` y navegador simulado | `cognito_social_auth_data_source_test.dart` |
| Widget | pantallas y flujos completos sobre `ElsaApp` | `login_page_test.dart`, `register_page_test.dart`, `onboarding_flow_test.dart`, `profile_flow_test.dart`, `coach_flow_test.dart`, `social_flow_test.dart`, `clubs_flow_test.dart`, `challenges_flow_test.dart` |

Pautas:
- `initTestDependencies()` (en `auth_test_helpers.dart`) registra fuentes simuladas sin latencia.
- `ElsaApp(useGoogleFonts: false)` para no descargar fuentes.
- No usar `pumpAndSettle` con la vista de carga (animación infinita): usar `settle(tester)` / `pump` con duración.
- `OnboardingWorld` (en `onboarding_test_helpers.dart`) conserva las fuentes simuladas entre reinicios para probar «cerrar y volver a abrir la app». Dentro de `testWidgets`, reiniciar con `tester.runAsync(world.restart)`: `sl.reset` cierra blocs y se cuelga bajo el tiempo simulado.
- En tests de bloc, crear la espera (`stream.firstWhere`) **antes** de despachar el evento.
- Entreno: `TrainingWorld` (en `training_test_helpers.dart`) arma los repositorios reales de objetivos y Entreno con fuentes sin latencia y hoy = `testNow` (jueves 10 de diciembre de 2026). El flujo de widget (`training_flow_test.dart`) usa teléfono de 390 × 844 y de 360 × 640, y prueba el tema claro.
- Integraciones: `IntegrationsWorld` (en `integrations_test_helpers.dart`) arma el repositorio real de integraciones y el de objetivos con fuentes sin latencia. `integrations_flow_test.dart` prueba en teléfono conectar Strava (y la sesión de hoy hecha en Entreno), desconectar con confirmación, permiso de salud negado, cuenta ligada a otro perfil, tema claro a 360 × 640 y compartir la ubicación. `live_tracking_test.dart` cubre validadores, casos de uso y `TrackingBloc`.
- Feed social: `SocialWorld` (en `social_test_helpers.dart`) arma los repositorios reales de social, perfil y objetivos con fuentes sin latencia. El flujo (`social_flow_test.dart`) usa teléfono de 390 × 844 y de 320 × 568 con tema claro y letra al 130 %.
- Clubes: `ClubsWorld` (en `clubs_test_helpers.dart`) arma el repositorio real con el simulador sin latencia; `flush()` deja llegar los cambios del stream antes de mirar el estado. El flujo (`clubs_flow_test.dart`) recorre unirse, solicitar, salir, roles, formularios, chat y beneficio en teléfono, también a 320 × 568 con tema claro y letra grande.
- Retos: `ChallengesWorld` (en `challenges_test_helpers.dart`) une los repositorios reales de retos, clubes, objetivos e integraciones, con Garmin listo para traer una salida de 27,4 km de hoy. `challenges_domain_test.dart` prueba las reglas con hora fija; `challenges_flow_test.dart` recorre en teléfono unirse, sumar, celebrar, compartir, ranking, salir, filtros, crear y cerrar, también a 320 × 568 con tema claro y letra grande.
- Notificaciones: `NotificationsWorld` (en `notifications_test_helpers.dart`) usa las dependencias de la app con los simuladores sin latencia y el perfil de Laura cargado; el permiso parte sin pedir. `notifications_domain_test.dart` prueba destinos, grupos, silencio y validadores con hora fija; `notifications_blocs_test.dart`, bandeja, acciones, contador, preferencias y permiso; `notifications_flow_test.dart` recorre en teléfono el aviso, la campana, la bandeja, aprobar una solicitud, apagar un tipo, abrir sin sesión y 320 × 568 con tema claro y letra grande. En las demás pruebas el permiso ya está dado para que la hoja no aparezca.
- Pagos: `billing_test_helpers.dart` trae `StubBilling` (repositorio mínimo con `has`, `watch` y `setPro`) para que las pruebas de otros features compren Pro sin pasar por el asistente; `billing_flow_helpers.dart` trae `payWithCard` y `buyProAndContinue` (tarjeta, aceptar, autorizar y pagar en la app completa). `billing_domain_test.dart` (derechos con reloj fijo, reglas, validadores), `billing_blocs_test.dart` (compra aprobada, rechazada, cancelada, en validación, verificando, doble toque, mismo plan, restaurar, cancelar, cambiar de plan, regalo) y `billing_flow_test.dart` (chip → comparación → compra, rechazada, restaurar, Mi plan y cancelar, pagar un evento aprobado / rechazado / en proceso y pantalla pequeña en tema claro). Las pruebas que usan `initTestDependencies` sin pantallas cargan antes el perfil (el plan es de cada persona). El muro → compra → vuelta se prueba también en clubes, retos, coach y objetivos.
- Coach: `coach_domain_test.dart` (validadores, simulador, repositorio, contexto, propuestas y modelos), `coach_bloc_test.dart` (respuesta completa, error a mitad y reenviar, sin conexión, rechazado, detener, cerrar, cupo, propuestas, receta, borrar historial) con el repositorio real y el simulador sin pausas (detener usa 20 ms entre trozos). `coach_flow_test.dart` prueba en teléfono abrir el coach, enviar, sugerencias, aceptar una propuesta y verla en Entreno, reenviar tras un error, cupo, receta, borrar historial, entrar desde `/sesion` y el tema claro. Sin `pumpAndSettle` mientras se ven los tres puntos o esqueletos.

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

- **Simulado**: correo/contraseña, registro, verificación, recuperación, términos y reactivar cuenta (`FakeAuthRemoteDataSource`); backend de onboarding, conexión de dispositivos y permiso de salud (`FakeOnboardingRemoteDataSource`, `FakeHealthPermissionService`). Inicio: próximo evento y mensaje del coach (`FakeHomeRemoteDataSource`, con banderas para hacer fallar cada parte). En la app la persona ya está unida a «Maratón de Medellín» con el 40 % del plan (`FakeGoalsRemoteDataSource(activeGoalId:)`).
- **Simulado en objetivos y plan** (`FakeGoalsRemoteDataSource`): catálogo (5 objetivos), búsqueda, sugerencias y 409; ranking (lleno, vacío y con estadísticas apagadas); unirse y plan actual; rutas propuestas por nombre; generación del plan (fórmula de ritmo, tramos, hitos, hidratación y nutrición por hora) con 1,5 s de espera; regeneraciones (3); cambio de fecha; sesiones de la semana relativas a hoy (hecha, saltada, hoy, mañana), marcar como hecha, deshacer en 72 h, mover y enviar al dispositivo; Pro lo dice pagos (`isPro`). Lo único real es elegir y leer el GPX.
- **Pendiente en objetivos y plan**: backend real; diseño de escritorio (se ve la versión móvil centrada); el gráfico de cada bloque de la sesión (hoy el hueco de SD 11.18); puente de mantenimiento si el objetivo está a más de 24 semanas; desde dónde se entra a objetivos (hoy, la tarjeta provisional de Entreno). En macOS se añadió `com.apple.security.files.user-selected.read-only` para el selector de archivos.
- **Simulado en Entreno** (`FakeTrainingRemoteDataSource`): rendimiento de hoy como en Penpot (Fitness 56, Fatiga 57, Forma -1, ACWR 0,59, ramp-up +0, «Óptimo») y una curva suave para los demás días; mensaje del coach; recuperación con Garmin Health (HRV 62 ms, FC en reposo 58 ppm, sueño 7 h 20 min) o sin dispositivo hasta guardarla a mano; zonas de FC con FC máx 192; banderas para hacer fallar cada parte. Las sesiones vienen del simulado de objetivos: la semana actual (hecha, saltada, hoy, mañana), 4 semanas atrás y la siguiente.
- **Pendiente en Entreno**: escritorio y tableta (ENT-001 a ENT-005, incluido el límite de 4 semanas hacia adelante, que solo aparece en escritorio); Histórico, Nutrición y Bienestar («Muy pronto»); zonas de potencia; las gráficas de líneas son propuestas (Penpot solo tiene columnas); «Hablar con coach» abre la conversación con el coach; pagos reales de Premium.
- **Pendiente en Inicio**: escritorio y tableta (INI-001, se acordó solo móvil); Configuración y fila del evento («Muy pronto»).
- **Simulado en integraciones** (`FakeIntegrationsRemoteDataSource`, `FakeProviderAuthDataSource`, `FakeHealthDataSource`): Strava conectado (última sincronización hoy, 6:12 a. m.), Garmin con reconexión necesaria, Polar con error y el resto desconectado; banderas para cuenta ligada a otro perfil, sincronización fallida, autorización cancelada y permiso negado. La primera sincronización de cada proveedor trae una salida en bici de hoy y un rodaje de hace dos días; Apple Health, una salida en bici de hoy.
- **Simulado en compartir mi ubicación** (`FakeLiveTrackingRemoteDataSource`, `FakeLocationDataSource`): contacto «Marta Gómez · 300 123 4567» y estatura 1,74 m solo sin perfil (en la app salen del perfil), seguimiento abierto en otro lado, números sin WhatsApp y permiso de ubicación que se concede al abrir Ajustes.
- **Pendiente en integraciones**: historial, filtros, detalle y registro manual de actividades (no hay diseño); Health Connect en Android; escritorio (ACT-001), «Próximamente» de ACT-003 y la página web pública del seguimiento (ACT-009); logos de Hammerhead y Apple Health. Las integraciones del onboarding (`features/onboarding`, `/dispositivos`) son otra fuente de verdad: falta unificarlas. Paquetes y permisos por decidir (no se agregó ninguno):

| Para | Paquete | Permisos / notas |
|---|---|---|
| Apple Health (y Health Connect) | `health` | iOS: `NSHealthShareUsageDescription` y capacidad HealthKit; Android: permisos de Health Connect |
| OAuth de proveedores | `flutter_web_auth_2` (ya está) | esquema de vuelta por proveedor; el canje del código lo hace el backend |
| Ubicación en segundo plano | `geolocator` (o `background_location`) | iOS: `NSLocationWhenInUseUsageDescription`, `NSLocationAlwaysAndWhenInUseUsageDescription`, `UIBackgroundModes: location`; Android: `ACCESS_FINE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_LOCATION` |
| Abrir Ajustes | `app_settings` (o `permission_handler`) | — |
| Envío por WhatsApp | ninguno en la app | backend con la API de WhatsApp Business |

- **Simulado en perfil** (`FakeProfileRemoteDataSource`, `FakeProfilePhotoSource`, 500 ms de espera): Laura Gómez (`laura.gomez@ejemplo.co` y las cuentas sociales) con los datos de PER-007, la disponibilidad de PER-013, zonas estimadas del 2 dic 2026 (FTP 240 W, umbral de FC 168 lpm), objetivo 60 kg; resumen de Mi Perfil (racha 12 días, 30 días como Penpot y los demás periodos escalados, actividad reciente; los clubes salen de `features/clubs/`). `u-laura` ya trae fecha, peso (62 kg) y estatura (168 cm), no sexo ni nivel, para que el onboarding siga pidiéndolos. Banderas `noActivities`, `failLoads`, `failSaves`, `failSummary`. Desactivar (30 días para reactivar) y eliminar la cuenta están simulados en `FakeAuthRemoteDataSource`.
- **Pendiente en perfil**: escritorio (PER-001); elegir y subir la foto (paquete de cámara o galería por decidir); URL de Términos y Privacidad; «Ver todo» de actividad y objetivos, «Deporte principal» y «Zona de privacidad del mapa» («Muy pronto»); zonas de carrera y natación; «Mis objetivos» y «Mi plan» con esqueletos como en Penpot. Falta que diseño valide lo propuesto: zonas de FC, edición por zona, «Restablecer», grupo «Cuenta», fila «Nutrición», campo «Nivel», «Recordatorios de entreno», `ElsaSelectField`, el diálogo de cambios sin guardar y el color de la zona 6.
- **Simulado en el coach** (`FakeCoachRemoteDataSource`, 60 ms entre trozos y 400 ms al abrir): equipo de tres agentes sin historial ni estilo; respuestas por palabras clave («suavizar», «dormí mal» o «cansado» → propuesta Suavizar al 75 %; «mover» o «cambiar» → mover al día siguiente; «descansar» → omitir; «hola» o «ideas» → sugerencias; «resumen»; «métricas» o «ftp»; «receta» → solo Pro o receta en viñetas; «error» → se corta a la mitad y al reenviar llega completa; «sin conexión» u «offline» → no disponible; «prohibido» → rechazado); cupo 1 / 15 al día; banderas `offline`, `failDelete` y `usedToday`. El estilo cambia el comienzo de las respuestas.
- **Pendiente en el coach**: backend real (contrato arriba); escritorio (COA-001, COA-011 y la capa Coach humano, COA-012 a COA-017); Analizar comida (COA-009, necesita paquete de cámara o galería, por decidir como la foto de perfil); la lista de «Conversaciones» (esqueleto como en Penpot). Falta que diseño valide lo propuesto: sugerencias rápidas, «Detener», tarjetas de resumen y métricas, el aviso de salud y su lugar, el menú ⋯ («Cambiar estilo», «Borrar historial»), «Propuesta descartada», mover y descansar como propuestas, ocultar la navegación con el teclado y el texto con formato.
- **Simulado en el feed social** (`FakeSocialRemoteDataSource`, 600 ms): sigo a Ana Restrepo, Carlos Mejía, Carlos Ríos y Julián Mora; sugeridos Andrés Rojas, Valeria Cano y Sofía Duarte (solo seguidores). 26 publicaciones en tres páginas; 128 seguidos y 214 seguidores. «Subida a Patios» nunca guarda el me gusta, «Salida cancelada» ya no está disponible, «Trote con vista» trae una foto rota y «Salida del club», 14 comentarios. Comentar o buscar `fallar` da error. Una publicación carga una foto real de `picsum.photos`. Banderas `failLoads`, `failMore`, `failSaves`, `followsNobody` y `quiet`.
- **Pendiente en el feed social**: backend real (contrato arriba); escritorio; mapa y gráfica reales en la tarjeta (en Penpot también son un hueco); elegir foto propia (paquete por decidir, como la de perfil); compartir fuera de la app (necesita un paquete; hoy «Muy pronto»); ver y desbloquear a quien se bloqueó; responder o dar me gusta a un comentario; avisos de me gusta y comentarios. Falta que diseño valide lo propuesto: detalle y comentarios, perfil público, publicar, reportar, bloquear, ocultar, textos y logros en el feed, TSS en lo compartido desde una sesión y la entrada «Publicar en el feed» de Mi Perfil.
- **Cognito QA**: Google funciona con `elsa360://elsa360.com/grant`; **Apple** falta habilitarlo en el App Client.
- **Pendiente**: abrir Términos y Privacidad (faltan URL y paquete), `/logout` de la Hosted UI, configuración de macOS (Keychain) y web (página de callback), backend para términos y perfil tras el acceso social.
- **Simulado en clubes** (`FakeClubsRemoteDataSource`, 600 ms; las fechas son relativas a hoy). Míos: «Elsa Club» (miembro, con eventos, retos, 13 destacados, chat y beneficio desbloqueado), «Grupeta La Calera» (privado, único administrador, solicitudes de Carlos Mejía y Valentina Cárdenas) y «Club Ciclístico Sabana» (administra junto a Andrés Rojas). Ajenos: «Club Gran Fondo» (solicitud pendiente), «Triatlón Medellín» (rechazada), «Trail Andes» (privado), «UCI Gran Fondo World Series Colombia» (público), «Rodadores del Norte» (unirse siempre falla), «Ruta 40» (ya no existe) y 16 más al buscar. Buscar o escribir en el chat `fallar` da error; responder a Valentina falla y la solicitud vuelve; un nombre repetido se rechaza. Con Freemium cabe un club más; el siguiente pide Pro. Banderas `failLoads`, `failMore`, `failSaves`, `offline` y `emptyWorld`.
- **Pendiente en clubes**: backend real (contrato arriba); escritorio (CLUB-017 a CLUB-019: panel del club, otorgar beneficio y asistencia por CSV); QR real (necesita un paquete, p. ej. `qr_flutter`) y escaneo en la tienda (CLUB-036, cámara); elegir logo, foto y ruta de un destacado (`ClubMediaSource`, hoy «Muy pronto»); compartir la invitación (hoy copia el enlace); chat en tiempo real (sección 16); fijar o borrar un destacado ya publicado; avisos. Los eventos del club están en [Eventos](#eventos). Falta que diseño valide lo propuesto: búsqueda, crear y editar club, miembros y roles, menú ⋯ del club, esqueletos, errores y vacíos, textos, y los límites de los campos. Contradicciones de Penpot por aclarar: «Club Gran Fondo» sale como privado y como público, y en RET-010 el título («Rodar 16.000 km») no coincide con la meta del grupo (5.000 km).
- **Simulado en retos** (`FakeChallengesRemoteDataSource`, 600 ms; fechas relativas a hoy; la lista completa está en el archivo). Para ver la celebración: unirse a «Rodar 20 km» y completar la sesión de hoy o sincronizar un dispositivo. «Rodar 100 km»: participo con 62 km y 41 en el ranking. «500 m de desnivel»: se llena justo al unirse. «Rodar 300 km»: unirse siempre falla. «Rodar 40 h»: lleno. «Rodar 400 km»: empieza en 5 días. «150.000 m de desnivel»: sin participantes. «Rodar 16.000 km»: meta muy exigente. Finalizados: «3 salidas de 60 km o más», «Correr 42 km» y «Rodar 250 km» (cerrado antes). De Elsa Club: tres. Banderas `failLoads`, `failMore`, `failSaves`, `failRecords`, `offline` y `emptyWorld`.
- **Pendiente en retos**: backend real (contrato arriba); escritorio; insignias (sin diseño); imagen de cada reto; avisos. Falta que diseño valide lo propuesto: selector Clubes | Retos de Comunidad, celebración y compartir, lleno, cerrado y próximo, lista de clubes inscritos, hoja «Tipo de meta», editar y cerrar, confirmación al salir, esqueletos y errores, y los límites de «muy exigente».
- **Simulado en eventos** (`FakeEventsRemoteDataSource`, 600 ms; fechas relativas a hoy; la lista completa está en el archivo). «Rodada ELSA x Ālma»: inscrita, con QR y sorteo. «Subida a La Calera»: inscribirse funciona. «Fondo nocturno a Zipaquirá»: lleno, entra a la lista de espera. «Fondo de la 80»: en espera (puesto 2). «Clásica ELSA»: de pago, se aprueba y pide los datos del perfil. «Rodada de pago rechazado»: no se aprueba. «Gran Fondo Pro»: gratis por ser Pro. «Gran Fondo Bogotá»: inscripción externa. «Trail Andes privado»: solicitar inscripción. «Vuelta al Embalse»: cancelado. «Rodadores del Norte»: inscribirse siempre falla. «Rodada en curso»: valido entradas (23 de 37; `QR-usado` → YA USADO, `QR-cancelado` → NO VÁLIDO, otro → NO ENCONTRADA). «Rodada del club hoy»: la organizo (pagos, recordatorios, inscribir asistente). «Gran Fondo Ciudad de México»: otra zona horaria. «Gran Fondo Medellín»: el de Inicio. Pasado «Vuelta a la Sabana»: se puede registrar como actividad. Soy staff de ELSA; el primer evento propio se crea y el segundo pide Pro. Banderas `failLoads`, `failMore`, `failSaves`, `offline` y `emptyWorld`.
- **Pendiente en eventos**: backend real (contrato arriba) y pasarela Wompi; escritorio, correos, push y feria (tableros descartados); avisos. Paquetes por decidir (no se agregó ninguno; hoy dicen «Muy pronto»):
- **Simulado en el Club ELSA** (`FakeClubElsaRemoteDataSource`, 500 ms; fechas relativas a hoy; los casos están en el archivo).
  - Escenarios (`ClubScenario`):
    - `level2` es el de la app: 8.500 para gastar, de los cuales 150 vencen en 7 días y 650 en 26; IB Sports 450 y Medivari 120; 1.500 puntos de nivel; 45 movimientos; puesto 14 de 230.
    - `level1`, `level3`, `level4` y `empty`.
  - Ganar puntos (propuesto): sesión +10, actividad +5, reto +200 y evento +40.
  - Pago (`FakePayment`): `approved`, `pending` o `rejected`.
  - Pedidos 1058 (enviado), 1042 (entregado hace 2 días, se puede devolver), 1031 (devuelto) y 1019 (rechazado). El bidón está agotado.
  - Bono desde el nivel 3, con 3 carreras.
  - Referidos: Andrés, Camila y Juliana.
  - Banderas: `failLoads`, `failSaves`, `offline`, `storeEnabled`, `bonusSoldOut` y `rankingWithoutMe`.
  - Ayudas de prueba: `approveReturn` y `setName`.
- **Pendiente en el Club ELSA**:
  - Backend real (contrato arriba) y back office.
  - Compartir fuera de la app: falta el paquete `share_plus` (por decidir); hoy se copia el enlace.
  - Falta que diseño valide lo propuesto: la tienda y el carrito completos, la hoja de pago, los resultados del pago, cancelar el pedido, la devolución, la tarjeta de Mi Perfil, el aviso al subir de nivel, la salida gratis como hoja con código, los vacíos y errores, y los textos `// propuesto`.
  - Diferencias con Penpot:
    - el saldo de ejemplo (900 en el diseño, 8.500 en el simulador, para poder canjear);
    - los lotes con vencimientos de unos 3 años en el diseño, frente a los 18 meses de la regla;
    - «puntos perdidos»: el diseño suma 265 y sus filas dan 280; la app suma las filas;
    - «3 amigos pagaron» con 2 que pagaron;
    - textos que el diseño corta.
- **Pendiente en pagos**: backend real (contrato arriba), pasarelas Wompi y Stripe y la decisión de vender en las tiendas (paquetes y configuración de App Store y Google Play por decidir con Pablo; hoy no se agregó ninguno). Textos legales de la compra (`proLegal`) propuestos: falta que los revise legal. Falta que diseño valide lo propuesto: la fila «Mi plan» en Editar perfil, «Elige tu plan» en Inicio con los precios del servidor, los avisos del plan en la bandeja, los avisos de pago de eventos y los textos marcados `// propuesto`.

| Para | Paquete | Permisos / notas |
|---|---|---|
| Abrir mapas y el enlace externo | `url_launcher` | iOS: `LSApplicationQueriesSchemes` (maps, comgooglemaps) |
| Agregar al calendario | `add_2_calendar` | iOS: `NSCalendarsUsageDescription`; Android: `READ_CALENDAR`/`WRITE_CALENDAR` |
| Recordatorio local | `flutter_local_notifications` | Android 13+: `POST_NOTIFICATIONS`, alarmas exactas |
| Leer el QR en la puerta | `mobile_scanner` | iOS: `NSCameraUsageDescription`; Android: `CAMERA` |
| Dibujar el QR | `qr_flutter` | — (hoy un cuadro con el código) |
| Logo del patrocinador | `image_picker` | iOS: `NSPhotoLibraryUsageDescription` |
| Compartir el evento | `share_plus` | — |
| «Cerca de mí» | `geolocator` | iOS: `NSLocationWhenInUseUsageDescription`; Android: `ACCESS_COARSE_LOCATION` |

  Falta que diseño valide lo propuesto: las reglas de tiempo (4 h, 2 h, 12 semanas), editar el evento, confirmación al cancelar, agenda por meses, «Pasados» como pantalla, el resultado «SIN QR», validar a mano, la hora del lugar en otra zona, «Registrar como actividad», esqueletos, errores y vacíos, y los textos marcados `// propuesto`.
- **Simulado en notificaciones** (`FakeNotificationsRemoteDataSource`, 500 ms; horas relativas a ahora; la lista completa está en el archivo): 23 en la bandeja, 7 sin leer. La invitación de Andrés Rojas a «Subida a La Calera» (aceptar me inscribe), la solicitud de Carlos Mejía a «Grupeta La Calera» (se aprueba) y la de Valentina Cárdenas (siempre falla y vuelve), una publicación borrada y un club que ya no existe (no disponibles) y la invitación a «Rodadores del Norte» (falla al aceptar). En la app llega una nueva sola a los 20 s (`notificationArrivalAfter`); en pruebas, `simulateArrival` y `simulateTap`. Push simulado (`FakePushNotificationsDataSource`: concede el permiso salvo con `grant: false`) y recordatorios en memoria (`FakeLocalRemindersDataSource`: la sesión de hoy a las 6:00 p. m., «Rodada ELSA x Ālma» un día antes y «Rodar 20 km» dos días antes de terminar). Banderas `failLoads`, `failMore`, `failSaves`, `offline` y `emptyWorld`.
- **Pendiente en notificaciones**: backend real (contrato arriba); escritorio (NOT-002); guardar el destino tocado sin sesión entre aperturas (hoy en memoria); abrir los ajustes del teléfono. Falta que diseño valide lo propuesto: grupos por día, deslizar para borrar con «Deshacer», «Aceptada» / «Rechazada», el aviso dentro de la app, esqueletos, errores y vacíos, las casillas nuevas y el horario de silencio en Preferencias, y los textos marcados `// propuesto`. En Penpot la solicitud es de «Andrés Rojas» a «Club Gran Fondo»; en el simulador es Carlos Mejía a «Grupeta La Calera», el club que administro. Paquetes y configuración nativa por decidir (no se agregó ninguno ni se tocaron `Info.plist`, `AndroidManifest.xml` ni archivos de Firebase):

| Para | Paquete | Permisos / notas |
|---|---|---|
| Push | `firebase_core` + `firebase_messaging` | `GoogleService-Info.plist` y `google-services.json`; iOS: capacidad Push Notifications, `UIBackgroundModes: remote-notification` y llave APNs en Firebase; Android 13+: `POST_NOTIFICATIONS` |
| Recordatorios del teléfono | `flutter_local_notifications` + `timezone` | Android: `SCHEDULE_EXACT_ALARM` (o `USE_EXACT_ALARM`) y `RECEIVE_BOOT_COMPLETED`; iOS: nada más |
| Abrir los ajustes del permiso | `app_settings` (o `permission_handler`) | — |

  Se implementan detrás de `PushNotificationsDataSource` y `LocalRemindersDataSource`; el resto de la app no cambia.
