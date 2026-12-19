# ELSA 360 · app móvil (Flutter)

Contexto para trabajar en este repo. La arquitectura completa está en
[docs/arquitectura.md](docs/arquitectura.md): léela antes de cambiar código.

## Reglas de trabajo (acordadas con Pablo)

- **Idioma**: conversación, textos de la app, comentarios y docs en español.
- **Paquetes**: no añadir ninguna dependencia nueva sin preguntar antes.
- **UI**: usar solo el tema (`lib/core/theme/`) y los componentes
  (`lib/core/widgets/`). Nada de colores, tamaños ni estilos escritos a
  mano. Si falta un componente, se crea en `core/widgets` y se avisa.
- **Diseño**: la fuente es Penpot. Lo que no venga de Penpot (textos,
  interacciones) se marca como propuesto (`// propuesto` en los textos).
- **Arquitectura**: capas dominio / datos / presentación; repositorios que
  devuelven `Result`; get_it (`sl`); bloc con evento y estado en `part`,
  **un solo estado** por bloc con `copyWith`, sin freezed; modelos con
  json_serializable (`.g.dart` versionados).
- **Textos**: todos en `lib/core/l10n/app_strings.dart`.
- **Commits**: solo cuando Pablo lo pida.
- Antes de dar algo por terminado: `dart format`, `flutter analyze` sin
  avisos y `flutter test` en verde.

## Comandos

```bash
flutter test                          # suite completa
flutter analyze
dart run build_runner build           # tras cambiar modelos
python3 tool/generate_app_icons.py    # icono y arranque nativos desde assets/logos/
flutter run --dart-define-from-file=.env.dev  # dev (api.dev.elsa360.com; faltan datos de Cognito)
flutter run --dart-define-from-file=.env.qa   # Cognito real (QA)
flutter run --dart-define-from-file=.env.prod # Cognito real (producción)
```

## Pendiente o por confirmar

- ¿Quitar el texto «ELSA360» bajo el logo en la cabecera de acceso?
- Nombre bajo el icono: se puso «ELSA 360» (Android e iOS); confirmar.
- Primeros pasos a pantalla completa antes de Inicio (`OnboardingPage`):
  se abre en cada apertura de la app mientras queden pasos con pantalla
  sin hacer, una página por paso pendiente: objetivo → cuéntanos de ti →
  disponibilidad → resumen → «Completa tus datos» → «Último paso»
  (dispositivos). «Saltar» (pasa al siguiente paso), la flecha atrás y la
  página «Completa tus datos» (título y orden) son propuestas.
- Apple en Cognito QA: falta habilitarlo en el App Client (AWS).
- Hammerhead y Apple Health no tienen logo en Penpot (cuadro gris).
- Peso y estatura usan `ElsaRulerPicker` (regla deslizable con − y +),
  componente propuesto que no está en Penpot: falta que diseño lo valide.
  Pasos: 0,5 kg y 1 cm; parten de 70 kg y 170 cm.
- Fecha de nacimiento usa `ElsaWheelDatePicker` (ruedas día · mes · año
  con la fecha en letras y la edad), también propuesto. Solo deja elegir
  edades de 16 a 100 años; parte del 1 de enero de hace 30 años.

- Objetivos y plan (`features/goals/`): la entrada es una tarjeta
  provisional en Inicio · Entreno (propuesta). «Hazte Pro» y
  «Reprogramar» abren el muro Pro (compra simulada). Propuestos sin
  Penpot: altimetría dibujada desde el GPX (`ElsaElevationProfile`), campo
  de hora (`ElsaTimeField`), fechas de carrera con ruedas, 7 días en
  «Reprogramar» (pasados deshabilitados) y el aviso «No encontramos esta
  carrera…». Escritorio pendiente.

- Inicio (`features/home/`, solo móvil): «Ver mi plan» y el calendario llevan a Entreno (propuesto); deslizar para
  refrescar (`ElsaRefresh`) es propuesto. Escritorio y tableta no se hacen.

- Entreno (`features/training/`, solo móvil, Hoy y Semana): falta que
  diseño valide lo propuesto sin Penpot: gráficas de líneas
  (`ElsaLineChart`), carrusel (`ElsaCarousel`), escala del estado
  (`ElsaReadinessScale`, tramo «Productivo»), selector de semana, chips de
  sección, «Marcar como hecha» y «Omitir sesión» en `/sesion`, esqueletos y
  error con «Reintentar». «Quiero mi plan de entrenamiento» pide Pro
  (muro) y abre la puerta del objetivo. Histórico, Nutrición y
  Bienestar dicen «Muy pronto». Sin límite de semanas hacia adelante (solo
  está en escritorio).

- Actividades e integraciones (`features/integrations/` y
  `features/live_tracking/`, solo móvil): falta que diseño valide las
  entradas propuestas (fila «Dispositivos» en Perfil, «Compartir mi
  ubicación» en Plan de hoy y en `/sesion`), la vuelta sola desde «STRAVA
  CONECTADO!», el estado «Conectando», la confirmación al desconectar y los
  avisos tras sincronizar. Enviar al dispositivo ahora pide Pro (ACT-005).
  Pendientes sin diseño: historial, filtros, detalle y registro manual de
  actividades, y Health Connect. Las integraciones del onboarding son otra
  fuente de verdad (falta unificar). Paquetes y permisos por decidir con
  Pablo: `health`, ubicación en segundo plano (`geolocator`), abrir Ajustes
  (`app_settings`); WhatsApp lo envía el backend. «Dispositivos» está ahora
  en Editar perfil · Cuenta.

- Perfil (`features/profile/`, solo móvil): es la fuente única de los datos
  de la persona (onboarding, objetivos, Entreno, Inicio y seguimiento lo
  leen de ahí). Falta que diseño valide lo propuesto: zonas de FC (Coggan
  sobre el umbral de FC), editar el final de cada zona, «Restablecer
  estimadas», el grupo «Cuenta» de Editar perfil, la fila «Nutrición», el
  campo «Nivel», «Recordatorios de entreno», `ElsaSelectField`, el diálogo
  «¿Salir sin guardar?» y el color de la zona 6. Cambiar la foto dice «Muy
  pronto»: falta decidir con Pablo el paquete de cámara o galería.
  Términos y Privacidad: falta la URL. Ver todo, Deporte principal y Zona
  de privacidad del mapa dicen «Muy pronto». «Mis QRs» abre `/mis-qrs`
  (eventos).

- Feed social (`features/social/`, solo móvil): Inicio muestra «Feed social»
  (solo a quien sigo) y «Mi feed» (lo mío). Todo pasa por `SocialChange`:
  no guardar conteos en otra parte; seguidos y seguidores de Mi Perfil
  también salen de ahí. Falta que diseño valide lo propuesto (no está en
  Penpot): detalle con comentarios, perfil público, publicar («Compartir
  actividad» en `/sesion` hecha y «Publicar en el feed» en Mi Perfil),
  reportar, bloquear, ocultar, textos, logros y fotos. Por decidir con Pablo:
  paquete para elegir foto (`image_picker`) y para compartir fuera de la app
  (`share_plus`); hoy dicen «Muy pronto». El mapa y la gráfica de la tarjeta
  son un hueco con icono, igual que en Penpot.

- Coach IA (`features/coach/`, solo móvil): el modelo vive en el backend
  (`CoachRemoteDataSource`, contrato en la guía); hoy responde
  `FakeCoachRemoteDataSource` (mensajes de prueba en el archivo). Las
  propuestas solo cambian el plan al confirmar (`AdjustSession` y
  `SkipSession` de objetivos; mover no pide Pro). Cupo 1 (Freemium) / 15
  (Pro) al día. Falta que diseño valide lo propuesto: sugerencias,
  «Detener», tarjetas de resumen y métricas, aviso de salud (primero del
  hilo), menú ⋯, «Propuesta descartada», mover y descansar, ocultar la
  navegación con el teclado y el texto con formato. Analizar comida espera
  el paquete de cámara; escritorio y capa Coach humano pendientes.

- Clubes (`features/clubs/`, solo móvil): Comunidad, «Tus clubes» de Inicio
  y «Clubes» de Mi Perfil comparten `MyClubsBloc`. Todo pasa por
  `ClubChange`: no guardar conteos ni roles en otra parte. Permisos en
  `ClubPermissions` (tabla en la guía); roles solo Miembro y Administrador.
  Free: 5 clubes contando solicitudes. El chat (16) amplía
  `club_content.dart`, no lo duplica; los eventos del club viven en
  `features/events/` y los retos en `features/challenges/`. Falta que diseño valide lo
  propuesto: buscar, crear y editar club, miembros y roles, menú ⋯, textos,
  vacíos y errores. Por decidir con Pablo: paquetes para el QR
  (`qr_flutter`), la cámara (escaneo CLUB-036), el logo y las fotos
  (`image_picker`) y compartir la invitación (`share_plus`; hoy copia el
  enlace).

- Retos (`features/challenges/`, solo móvil): Comunidad · Retos, detalle
  (`/reto`) y formulario (`/reto/datos`); los de ELSA y los de clubes son la
  misma entidad. Todo pasa por `ChallengeChange`: no guardar avances en otra
  parte. Las reglas (qué cuenta, ranking, permisos) están en
  `domain/services/` y en la guía; el backend debe aplicar las mismas.
  `ChallengeProgressBloc` suma solo al sincronizar o marcar una sesión y
  celebra una vez. Falta que diseño valide lo propuesto: selector Clubes |
  Retos, celebración, compartir, lleno, cerrado y próximo, clubes inscritos,
  «Tipo de meta», editar y cerrar, confirmación al salir y los límites de
  «muy exigente». Insignias pendientes (sin diseño). Lo que no
  se pudo enviar se guarda en el teléfono (`ChallengesLocalDataSource`).
  «Retos» de Mi Perfil sale de aquí (`GetMyChallenges`).

- Eventos (`features/events/`, solo móvil): Comunidad · Eventos, `/evento`,
  `/evento/datos`, `/evento/gestion`, `/evento/validar` y `/mis-qrs`. Una
  sola entidad `Event` para salidas, oficiales y de clubes (`ClubEvent`
  desapareció). Todo pasa por `EventChange`: no guardar inscritos ni cupos
  en otra parte. Reglas propuestas en `EventRules` (fin = inicio + 4 h,
  cancelar hasta que empieza, puerta desde 2 h antes, repetir máximo 12
  semanas) y permisos en `EventPermissions`; el backend debe aplicar las
  mismas. Free: 1 evento propio por venir. Pago con Wompi lo abre el
  backend (simulado). Mis QRs y la puerta funcionan sin conexión.
  Descartados: escritorio, correos, push y feria. Falta que diseño valide lo
  propuesto: las reglas de tiempo, editar, agenda por meses, «Pasados»,
  «SIN QR», validar a mano, hora del lugar, «Registrar como actividad» y
  los textos. Por decidir con Pablo (hoy «Muy pronto», `EventDevice`):
  `url_launcher` (mapas y enlace), `add_2_calendar`,
  `flutter_local_notifications`, `mobile_scanner`, `qr_flutter`,
  `image_picker`, `share_plus` y `geolocator` («Cerca de mí»).

- Notificaciones (`features/notifications/`, solo móvil): campana y
  bandeja (hoja, NOT-005), aviso al llegar una y «Activar notificaciones»
  (hoja, NOT-001, una vez tras la primera actividad). Sin rutas propias.
  Todo pasa por `NotificationChange` y el contador del repositorio: no
  guardar «sin leer» en otra parte (Inicio ya no lo trae). Las preferencias
  viven en el perfil (`NotificationPrefs`, con social, retos, coach y
  horario de silencio propuestos). Aceptar / Rechazar lo hace el dominio
  dueño (clubes y eventos, `DeclineEventInvite`). Push y recordatorios
  detrás de interfaces con simulados. Falta que diseño valide lo propuesto:
  grupos por día, deslizar para borrar con «Deshacer», «Aceptada» /
  «Rechazada», el aviso dentro de la app, el horario de silencio y los
  textos. Por decidir con Pablo: `firebase_core` + `firebase_messaging`,
  `flutter_local_notifications` + `timezone` y `app_settings` (con su
  configuración nativa). Escritorio (NOT-002) descartado.

- Pagos y suscripción (`features/billing/`, solo móvil): «Premium» y «Free»
  ahora son «Pro» y «Freemium». Todo pasa por `HasEntitlement` /
  `WatchEntitlements` (derechos = suscripción + fecha, en
  `EntitlementRules`): ningún feature pregunta por planes por su cuenta. El
  muro (`requestPro`) abre la compra y vuelve a la función. Todo simulado
  (`FakeBillingRemoteDataSource`, casos en el archivo; la app parte en
  prueba de 5 días). Prueba de 7 días ampliable a 14 con medio de pago;
  «Carreras: solo 1» = una carrera a la vez. El formulario de tarjeta está
  como en Penpot pero no guarda nada (va a la pasarela y vuelve un token).
  Por decidir con Pablo: vender en las tiendas (`in_app_purchase` /
  RevenueCat y su configuración) o fuera (Wompi y Stripe por el backend,
  `url_launcher`). Textos legales de la compra propuestos (falta legal).
  Falta que diseño valide la fila «Mi plan» de Editar perfil y lo marcado
  `// propuesto`. Pago de eventos: solo «aprobado» inscribe; en proceso o
  rechazado se ve en el evento (`EventPaymentState`).

- Integración con la API: auth ya va contra el backend real en dev, qa y
  prod (`ApiAuthRemoteDataSource`, `core/network/ApiClient`); el resto sigue
  simulado. Offline first con Hive cifrado (`core/storage/SecureHive`):
  sesión y tokens de auth en la caja `auth`. Avance por API en
  `apis_por_vista.csv` (`python3 tool/avance_apis.py`). Falta confirmar con
  backend los campos de las respuestas (la colección no trae ejemplos; ver
  la guía) y probar contra dev con un usuario real. Referidos sin endpoint.

- Club ELSA (`features/club_elsa/`, solo móvil): la sexta pestaña de la barra
  (antes de Perfil); tarjeta de resumen en Mi Perfil (la de Inicio se
  descartó). El backend decide los puntos: la app solo avisa con
  `SyncClubBalance` (sesión, actividad, reto, evento) y nunca suma. Todo
  pasa por `ClubElsaChange`: no guardar saldos en otra parte. Reglas en
  `domain/services/club_elsa_rules.dart` (vencen a 18 meses, FEFO, topes
  40 % y $ 200.000 / $ 20.000, devolución 5 días, reserva 30 min); el
  backend debe aplicar las mismas. Pro por `ProFeature.clubBenefits` y
  `fullRanking`. El dinero se paga con `PayOrderExternally` de billing.
  Falta que diseño valide lo propuesto: tienda, carrito, hoja de pago,
  resultados, cancelar pedido, devolución, tarjeta de Mi Perfil, aviso de
  nivel, salida gratis con código, ganar puntos (+10 / +5 / +200 / +40),
  bono de nivel 4 por 20.000 y los textos. Por decidir con Pablo:
  `share_plus` (hoy se copia el enlace). Back office y escritorio no se
  hacen en la app.

## Entorno

- No tener el proyecto en Escritorio/Documentos con iCloud: la firma de
  iOS falla con «resource fork, Finder information, or similar detritus
  not allowed» (status 255). Ubicación recomendada: `~/Development/`.
