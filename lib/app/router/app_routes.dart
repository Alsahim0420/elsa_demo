import '../../features/challenges/domain/entities/challenge.dart';
import '../../features/challenges/presentation/bloc/challenge_detail/challenge_detail_bloc.dart'
    show ChallengeTab;
import '../../features/clubs/presentation/bloc/club_detail/club_detail_bloc.dart'
    show ClubSection;
import '../../features/billing/domain/entities/payment.dart';
import '../../features/billing/domain/entities/pro_feature.dart';
import '../../features/club_elsa/domain/entities/club_store.dart';
import '../../features/coach/domain/entities/coach_agent.dart';
import '../../features/events/domain/entities/event_ticket.dart';
import '../../features/integrations/domain/entities/integration_provider.dart';
import '../../features/profile/domain/entities/profile.dart';
import '../../features/social/domain/entities/social_post.dart';

/// Nombres de ruta de la app.
abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/registro';
  static const verify = '/verificar';
  static const resetPassword = '/recuperar';
  static const deactivated = '/cuenta-desactivada';
  static const home = '/inicio';

  /// Pantalla de dispositivo de la entrada a la app (onboarding).
  static const onboardingEntry = '/bienvenida';

  /// Pantalla de dispositivo desde «Sincroniza tus dispositivos».
  static const devices = '/dispositivos';
  static const designSystem = '/sistema-de-diseno';

  /// Objetivos y plan (Penpot · 03).
  static const goal = '/objetivo';
  static const racePlanEntry = '/plan-de-carrera/nuevo';
  static const ownRace = '/mi-propia-carrera';
  static const racePlanSetup = '/plan-de-carrera/datos';
  static const racePlan = '/plan-de-carrera';
  static const session = '/sesion';

  /// Actividades e integraciones (Penpot · 06).
  static const integrations = '/integraciones';
  static const oauthReturn = '/integraciones/vuelta';
  static const healthPermission = '/integraciones/salud';
  static const shareLocation = '/compartir-ubicacion';

  /// Perfil, datos y zonas (Penpot · 07).
  static const editProfile = '/perfil/editar';
  static const personalData = '/perfil/datos';
  static const trainingZones = '/perfil/zonas';
  static const availability = '/perfil/disponibilidad';
  static const nutrition = '/perfil/nutricion';
  static const preferences = '/perfil/preferencias';
  static const privacy = '/perfil/privacidad';

  /// Coach IA (Penpot · 08): la conversación fuera del shell.
  static const coachChat = '/coach/conversacion';

  /// Feed social (Penpot · 09).
  static const discover = '/deportistas';
  static const post = '/publicacion';
  static const athlete = '/deportista';
  static const composePost = '/publicar';
  static const postVisibility = '/publicacion/visibilidad';

  /// Clubes (Penpot · 10).
  static const clubSearch = '/clubes';
  static const club = '/club';
  static const clubForm = '/club/datos';
  static const clubMembers = '/club/miembros';
  static const clubChat = '/club/chat';
  static const clubBenefit = '/club/beneficio';
  static const clubBenefitCode = '/club/beneficio/codigo';
  static const clubContentForm = '/club/publicar';

  /// Retos (Penpot · 11).
  static const challenge = '/reto';
  static const challengeForm = '/reto/datos';

  /// Eventos y salidas (Penpot · 12).
  static const events = '/eventos';
  static const pastEvents = '/eventos/pasados';
  static const event = '/evento';
  static const eventForm = '/evento/datos';
  static const eventManage = '/evento/gestion';
  static const checkIn = '/evento/validar';
  static const tickets = '/mis-qrs';
  static const ticket = '/mis-qrs/entrada';

  /// Pagos y suscripción (Penpot · 14).
  static const pro = '/pro';
  static const checkout = '/pro/compra';
  static const myPlan = '/mi-plan';
  static const redeemGift = '/mi-plan/canjear';
  static const restorePurchases = '/mi-plan/restaurar';

  /// Club ELSA y tienda (Penpot · 18). El resumen es la pestaña Club.
  static const clubPoints = '/club-elsa/puntos';
  static const clubBrands = '/club-elsa/marcas';
  static const clubRanking = '/club-elsa/ranking';
  static const clubMissedPoints = '/club-elsa/puntos-perdidos';
  static const clubBenefits = '/club-elsa/beneficios';
  static const clubRaceBonus = '/club-elsa/bono';
  static const clubReferrals = '/club-elsa/referidos';
  static const store = '/tienda';
  static const product = '/tienda/producto';
  static const cart = '/tienda/carrito';
  static const orders = '/tienda/pedidos';
  static const order = '/tienda/pedido';
  static const orderReturn = '/tienda/pedido/devolucion';

  /// Pantallas que se ven sin sesión.
  static const public = {login, register, resetPassword};

  /// Pantallas con sesión y la entrada hecha.
  static const signedIn = {
    home,
    devices,
    goal,
    racePlanEntry,
    ownRace,
    racePlanSetup,
    racePlan,
    session,
    integrations,
    oauthReturn,
    healthPermission,
    shareLocation,
    editProfile,
    personalData,
    trainingZones,
    availability,
    nutrition,
    preferences,
    privacy,
    coachChat,
    discover,
    post,
    athlete,
    composePost,
    postVisibility,
    clubSearch,
    club,
    clubForm,
    clubMembers,
    clubChat,
    clubBenefit,
    clubBenefitCode,
    clubContentForm,
    challenge,
    challengeForm,
    events,
    pastEvents,
    event,
    eventForm,
    eventManage,
    checkIn,
    tickets,
    ticket,
    pro,
    checkout,
    myPlan,
    redeemGift,
    restorePurchases,
    clubPoints,
    clubBrands,
    clubRanking,
    clubMissedPoints,
    clubBenefits,
    clubRaceBonus,
    clubReferrals,
    store,
    product,
    cart,
    orders,
    order,
    orderReturn,
  };

  /// Accesibles con cualquier estado (herramientas internas).
  static const open = {designSystem};
}

/// Argumentos de [AppRoutes.login].
class LoginArgs {
  const LoginArgs({this.passwordUpdated = false});

  /// Muestra «Contraseña actualizada con éxito».
  final bool passwordUpdated;
}

/// Argumentos de [AppRoutes.register].
class RegisterArgs {
  const RegisterArgs({this.referralCode});
  final String? referralCode;
}

/// Argumentos de [AppRoutes.resetPassword].
class ResetPasswordArgs {
  const ResetPasswordArgs({this.email = ''});

  /// Correo ya escrito en Entrada, para no repetirlo.
  final String email;
}

/// Pestañas de Inicio (navegación inferior), en orden.
enum HomeTab { home, training, coach, community, club, profile }

/// Secciones de Entreno (chips bajo el título).
enum TrainingSection { today, week, history, nutrition, wellness }

/// Secciones de la pestaña Comunidad (propuesto: Penpot dibuja las dos sin
/// decir cómo se pasa de una a otra).
enum CommunitySection { clubs, challenges, events }

/// Argumentos de [AppRoutes.home]: la pestaña que se abre (y la sección de
/// Entreno o de Comunidad).
class HomeArgs {
  const HomeArgs({
    this.tab = HomeTab.home,
    this.trainingSection = TrainingSection.today,
    this.communitySection = CommunitySection.clubs,
  });
  final HomeTab tab;
  final TrainingSection trainingSection;
  final CommunitySection communitySection;
}

/// Argumentos de [AppRoutes.coachChat].
class CoachChatArgs {
  const CoachChatArgs({
    this.agentId = CoachAgent.coachId,
    this.origin = CoachOrigin.session,
    this.sessionId,
  });
  final String agentId;
  final CoachOrigin origin;

  /// La sesión que se está viendo (contexto para el coach).
  final String? sessionId;
}

/// Argumentos de [AppRoutes.goal].
class GoalArgs {
  const GoalArgs(this.goalId);
  final String goalId;
}

/// Argumentos de [AppRoutes.racePlanSetup] y [AppRoutes.racePlan].
class RacePlanArgs {
  const RacePlanArgs(this.goalId);
  final String goalId;
}

/// Argumentos de [AppRoutes.session].
class SessionArgs {
  const SessionArgs(this.sessionId);
  final String sessionId;
}

/// Argumentos de [AppRoutes.oauthReturn]: cómo volvió la autorización.
class OAuthReturnArgs {
  const OAuthReturnArgs(this.provider, {this.linkedElsewhere = false});
  final IntegrationProvider provider;

  /// La cuenta ya está en otro perfil de ELSA («ERROR DE CONEXION»).
  final bool linkedElsewhere;
}

/// Argumentos de [AppRoutes.trainingZones]: deporte y métrica que se abren.
class ZonesArgs {
  const ZonesArgs({
    this.sport = ProfileSport.cycling,
    this.metric = ZoneMetric.power,
  });
  final ProfileSport sport;
  final ZoneMetric metric;
}

/// Argumentos de [AppRoutes.post].
class PostArgs {
  const PostArgs(this.postId, {this.focusComment = false});
  final String postId;

  /// Abre con el teclado listo para comentar.
  final bool focusComment;
}

/// Argumentos de [AppRoutes.athlete].
class AthleteArgs {
  const AthleteArgs(this.athleteId);
  final String athleteId;
}

/// Argumentos de [AppRoutes.composePost]: la sesión hecha o el logro que se
/// comparte; sin nada, se publica un texto.
class ComposePostArgs {
  const ComposePostArgs({this.sessionId, this.achievement});
  final String? sessionId;
  final PostAchievement? achievement;

  PostSource get source =>
      PostSource(sessionId: sessionId, achievement: achievement);
}

/// Argumentos de [AppRoutes.postVisibility]. Devuelve la opción guardada.
class PostVisibilityArgs {
  const PostVisibilityArgs({required this.title, required this.selected});
  final String title;
  final ActivityVisibility selected;
}

/// Argumentos de las pantallas de un club: [AppRoutes.club],
/// [AppRoutes.clubMembers], [AppRoutes.clubChat] y [AppRoutes.clubBenefit].
class ClubArgs {
  const ClubArgs(this.clubId, {this.name = '', this.section});
  final String clubId;

  /// Título de la pantalla.
  final String name;

  /// Sección que se abre (solo [AppRoutes.club]).
  final ClubSection? section;
}

/// Argumentos de [AppRoutes.clubForm]: el club que se edita, o `null` para
/// crear uno.
class ClubFormArgs {
  const ClubFormArgs({this.clubId});
  final String? clubId;
}

/// Argumentos de [AppRoutes.challenge].
class ChallengeArgs {
  const ChallengeArgs(this.challengeId, {this.tab});
  final String challengeId;

  /// Pestaña que se abre; por defecto, Info.
  final ChallengeTab? tab;
}

/// Argumentos de [AppRoutes.challengeForm]: el club y, para editar, el reto.
class ChallengeFormArgs {
  const ChallengeFormArgs(this.clubId, {this.editing});
  final String clubId;
  final Challenge? editing;
}

/// Argumentos de [AppRoutes.clubContentForm]: nuevo destacado.
class ClubContentFormArgs {
  const ClubContentFormArgs(this.clubId);
  final String clubId;
}

/// Argumentos de [AppRoutes.clubBenefitCode].
class ClubBenefitCodeArgs {
  const ClubBenefitCodeArgs(this.title);

  /// «20% en tienda».
  final String title;
}

/// Argumentos de [AppRoutes.events]: la pestaña que se abre.
class EventsArgs {
  const EventsArgs({this.mine = false});

  /// «Mis eventos» (si no, «Descubrir»).
  final bool mine;
}

/// Argumentos de [AppRoutes.event] y [AppRoutes.eventManage].
class EventArgs {
  const EventArgs(this.eventId);
  final String eventId;
}

/// Argumentos de [AppRoutes.eventForm]: crear (del club [clubId]) o editar
/// [eventId].
class EventFormArgs {
  const EventFormArgs({this.eventId, this.clubId});
  final String? eventId;
  final String? clubId;
}

/// Argumentos de [AppRoutes.checkIn]: el evento, si se abre desde él.
class CheckInArgs {
  const CheckInArgs({this.eventId});
  final String? eventId;
}

/// Argumentos de [AppRoutes.ticket] (EVT-025).
class TicketArgs {
  const TicketArgs(this.ticket);
  final EventTicket ticket;
}

/// Argumentos de [AppRoutes.pro]: la función que se quiso usar, si viene
/// de un muro (PAG-002).
class ProArgs {
  const ProArgs({this.feature});
  final ProFeature? feature;
}

/// Argumentos de [AppRoutes.checkout]. Sin [mode] empieza en «Elige cómo
/// continuar»; [planId] deja un plan elegido.
class CheckoutArgs {
  const CheckoutArgs({this.feature, this.mode, this.planId});
  final ProFeature? feature;
  final CheckoutMode? mode;
  final String? planId;
}

/// Argumentos de [AppRoutes.clubPoints]: la pestaña que se abre.
class ClubPointsArgs {
  const ClubPointsArgs({this.expiring = false});

  /// Abre «Por vencer» (desde el aviso de vencimiento).
  final bool expiring;
}

/// Argumentos de [AppRoutes.product].
class ProductArgs {
  const ProductArgs(this.id, {this.product});
  final String id;

  /// Ya cargado en el catálogo: se muestra mientras llega.
  final Product? product;
}

/// Argumentos de [AppRoutes.order] y [AppRoutes.orderReturn].
class OrderArgs {
  const OrderArgs(this.id, {this.order});
  final String id;
  final Order? order;
}
