import '../../../../core/domain/person_ref.dart';

/// Grupos de avisos que la persona puede apagar en Preferencias (PER-014).
/// `account`: la cuenta y el plan Pro. Siempre activa: no se puede apagar
/// en preferencias (propuesto).
enum NotificationCategory {
  social,
  clubs,
  events,
  challenges,
  training,
  coach,
  account,
}

/// Qué pasó. Cada tipo tiene su texto (`AppStrings.notification…`) y su
/// destino (`NotificationRouter`).
enum NotificationType {
  // Social
  postLiked(NotificationCategory.social),
  postCommented(NotificationCategory.social),
  newFollower(NotificationCategory.social),

  // Clubes
  clubJoinRequest(NotificationCategory.clubs),
  clubRequestAccepted(NotificationCategory.clubs),
  clubRoleChanged(NotificationCategory.clubs),
  clubMessage(NotificationCategory.clubs),
  clubEventCreated(NotificationCategory.clubs),

  // Eventos
  eventInvite(NotificationCategory.events),
  eventRegistered(NotificationCategory.events),
  eventWaitlistPromoted(NotificationCategory.events),
  eventCancelled(NotificationCategory.events),
  eventReminder(NotificationCategory.events),

  // Retos
  challengeStarted(NotificationCategory.challenges),
  challengeEndingSoon(NotificationCategory.challenges),
  challengeGoalReached(NotificationCategory.challenges),
  clubChallengeCreated(NotificationCategory.challenges),

  // Entreno y coach
  sessionToday(NotificationCategory.training),
  coachMessage(NotificationCategory.coach),

  // Plan Pro (llegan del servidor de pagos; propuestos)
  proTrialEnding(NotificationCategory.account),
  proPaymentConfirmed(NotificationCategory.account),
  proRenewalFailed(NotificationCategory.account),

  // Club ELSA (los manda el servidor del Club; propuestos)
  clubPointsExpiring(NotificationCategory.account),
  clubLevelUp(NotificationCategory.account),
  clubOrderShipped(NotificationCategory.account),
  clubReturnApproved(NotificationCategory.account);

  const NotificationType(this.category);
  final NotificationCategory category;
}

/// A qué se refiere la notificación.
enum NotificationTargetKind {
  post,
  athlete,
  club,
  clubChat,
  event,
  challenge,
  session,
  coach,

  /// «Mi plan» (sin id).
  plan,

  /// Club ELSA: puntos por vencer (sin id).
  clubPoints,

  /// Club ELSA: beneficios de nivel (sin id).
  clubBenefits,

  /// Un pedido de la tienda.
  order,
}

class NotificationTarget {
  const NotificationTarget({
    required this.kind,
    required this.id,
    this.name = '',
    this.available = true,
  });

  final NotificationTargetKind kind;
  final String id;

  /// Nombre del club, evento o reto (para el texto).
  final String name;

  /// `false` si ya no existe o ya no tengo acceso (lo dice el servidor).
  final bool available;
}

/// Acción que se puede hacer sin salir de la bandeja (NOT-005).
enum NotificationActionKind {
  /// «Aceptar» / «Rechazar» una solicitud de unión a un club que administro.
  clubRequest,

  /// «Aceptar» / «Rechazar» la invitación a un evento.
  eventInvite,
}

enum NotificationActionState { pending, accepted, declined }

class NotificationAction {
  const NotificationAction({
    required this.kind,
    this.state = NotificationActionState.pending,
    this.requestId,
  });

  final NotificationActionKind kind;
  final NotificationActionState state;

  /// Solicitud del club que se responde.
  final String? requestId;

  bool get isPending => state == NotificationActionState.pending;

  NotificationAction withState(NotificationActionState value) =>
      NotificationAction(kind: kind, state: value, requestId: requestId);
}

/// Una notificación de la bandeja (NOT-005) o de un push.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.target,
    this.read = false,
    this.actor,
    this.othersCount = 0,
    this.clubName,
    this.eventAt,
    this.admin = false,
    this.preview,
    this.action,
  });

  final String id;
  final NotificationType type;
  final DateTime createdAt;
  final NotificationTarget target;
  final bool read;

  /// Quien lo hizo (me gusta, comentario, solicitud, invitación…).
  final PersonRef? actor;

  /// Los demás que hicieron lo mismo («Ana y 3 más»).
  final int othersCount;

  /// Club en el que pasó (rodada, chat, rol, reto del club).
  final String? clubName;

  /// Fecha del evento o la sesión.
  final DateTime? eventAt;

  /// Cambio de rol: ahora administro.
  final bool admin;

  /// Lo que dice el comentario o el mensaje.
  final String? preview;
  final NotificationAction? action;

  NotificationCategory get category => type.category;

  /// Tiene una acción en línea sin responder y se puede usar.
  bool get canAct => target.available && (action?.isPending ?? false);

  AppNotification copyWith({bool? read, NotificationAction? action}) =>
      AppNotification(
        id: id,
        type: type,
        createdAt: createdAt,
        target: target,
        read: read ?? this.read,
        actor: actor,
        othersCount: othersCount,
        clubName: clubName,
        eventAt: eventAt,
        admin: admin,
        preview: preview,
        action: action ?? this.action,
      );
}
