import 'dart:async';

import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/app_notification.dart';
import '../models/notification_models.dart';
import 'notifications_exception.dart';
import 'notifications_remote_data_source.dart';
import 'push_notifications_data_source.dart';

/// Servidor de notificaciones simulado. Cada persona tiene su bandeja; las
/// horas son relativas a ahora. Los ids de lo que nombran son los de los
/// demás simuladores (clubes, eventos, retos, feed, objetivos y coach).
///
/// **Bandeja** (23, de 10 en 10; 7 sin leer):
/// - Hoy: «Nueva rodada en Club Gran Fondo» (Rodada ELSA x Ālma), la
///   **invitación** de Andrés Rojas a «Subida a La Calera» (Aceptar la
///   inscribe; Rechazar la descarta), las **solicitudes** de Carlos Mejía
///   (se aprueba) y de Valentina Cárdenas (**siempre falla** y se revierte)
///   a «Grupeta La Calera», «Ana Restrepo y 3 más» dieron me gusta, un
///   mensaje del coach y la sesión de hoy (leída).
/// - Ayer: un comentario de Carlos Ríos, Valeria Cano empezó a seguirme y
///   la meta cumplida de «Rodar 50 km».
/// - Esta semana: cupo liberado, inscripción confirmada, evento cancelado,
///   ahora administro «Club Ciclístico Sabana», me aceptaron en Elsa Club,
///   mensaje en el chat de Elsa Club, empezó «Rodar 100 km», «Rodar 20 km»
///   termina pronto, nuevo reto en Elsa Club y el recordatorio de un evento.
/// - Anteriores: me gusta en una publicación **borrada** y un mensaje de
///   «Ruta 40», un club que **ya no existe** (no disponibles), y la
///   invitación a «Rodadores del Norte», que **falla al aceptar**.
///
/// **Para probar el aviso y la insignia**: [simulateArrival] crea una nueva
/// y la manda por el push simulado; con [arrivalAfter] llega sola una vez
/// tras abrir la bandeja o el contador por primera vez (en la app, 20 s).
///
/// **Plan Pro**: los avisos de la suscripción (`proTrialEnding`,
/// `proPaymentConfirmed`, `proRenewalFailed`) los manda el servidor de
/// pagos; aquí se prueban con `simulateArrival(type: …)` y llevan a «Mi
/// plan». No están en la bandeja inicial.
///
/// **Club ELSA**: puntos por vencer, nuevo nivel, pedido enviado y
/// devolución aprobada también los manda el backend; con `simulateArrival`
/// llevan a «Por vencer», «Beneficios de nivel» y al pedido 1058.
///
/// **Recordatorios**: la sesión de hoy a las 6:00 p. m., «Rodada ELSA x
/// Ālma» un día antes y «Rodar 20 km» dos días antes de terminar.
///
/// **Banderas**: [failLoads], [failMore], [failSaves], [offline] y
/// [emptyWorld] (bandeja vacía).
class FakeNotificationsRemoteDataSource
    implements NotificationsRemoteDataSource {
  FakeNotificationsRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    this.pageSize = 10,
    this.failLoads = false,
    this.failMore = false,
    this.failSaves = false,
    this.offline = false,
    this.emptyWorld = false,
    this.push,
    this.arrivalAfter,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration latency;
  final int pageSize;
  bool failLoads;
  bool failMore;
  bool failSaves;
  bool offline;
  final bool emptyWorld;

  /// Por dónde llegan las nuevas (push simulado).
  final FakePushNotificationsDataSource? push;
  final Duration? arrivalAfter;
  final DateTime Function() _now;

  static const caleraClubId = 'c-calera';
  static const requestId = 'r-mejia';
  static const failRequestId = 'r-valentina';
  static const inviteEventId = 'ev-calera';
  static const failInviteEventId = 'ev-falla';
  static const deletedPostId = 'p-cancelada';
  static const goneClubId = 'c-ruta40';

  /// Ids de las notificaciones con acción (para pruebas).
  static const inviteId = 'n-invite';
  static const requestNotificationId = 'n-request';
  static const failRequestNotificationId = 'n-request-fail';
  static const deletedId = 'n-deleted';

  final Map<String, List<NotificationModel>> _inbox = {};
  final List<DeviceRegistrationModel> devices = [];
  int _created = 0;
  bool _arrivalStarted = false;
  Timer? _arrival;

  Future<void> _wait({bool fail = false}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) {
      throw const NotificationsException(NotificationsException.offline);
    }
    if (fail) throw const NotificationsException(NotificationsException.failed);
  }

  List<NotificationModel> _of(PersonRef me) {
    _startArrival(me);
    return _inbox.putIfAbsent(me.id, () => emptyWorld ? [] : _seed(me));
  }

  void _startArrival(PersonRef me) {
    final after = arrivalAfter;
    if (after == null || _arrivalStarted || push == null) return;
    _arrivalStarted = true;
    _arrival = Timer(after, () => simulateArrival(me));
  }

  void dispose() => _arrival?.cancel();

  int _index(List<NotificationModel> all, String id) {
    final i = all.indexWhere((n) => n.id == id);
    if (i < 0) {
      throw const NotificationsException(NotificationsException.notFound);
    }
    return i;
  }

  /// Crea una notificación nueva (por defecto, un me gusta de Julián Mora)
  /// y la envía por el push simulado. Devuelve su JSON.
  Map<String, dynamic> simulateArrival(
    PersonRef me, {
    NotificationType type = NotificationType.postLiked,
  }) {
    final n = NotificationModel(
      id: 'n-new-${++_created}',
      type: type,
      createdAt: _now(),
      actor: const NotificationActorModel(id: 'a-julian', name: 'Julián Mora'),
      target: switch (type) {
        NotificationType.clubPointsExpiring => const NotificationTargetModel(
          kind: NotificationTargetKind.clubPoints,
          id: 'club',
        ),
        NotificationType.clubLevelUp => const NotificationTargetModel(
          kind: NotificationTargetKind.clubBenefits,
          id: 'club',
        ),
        NotificationType.clubOrderShipped ||
        NotificationType.clubReturnApproved => const NotificationTargetModel(
          kind: NotificationTargetKind.order,
          id: 'o-1058',
        ),
        _ when type.category == NotificationCategory.account =>
          const NotificationTargetModel(
            kind: NotificationTargetKind.plan,
            id: 'plan',
          ),
        _ => NotificationTargetModel(
          kind: NotificationTargetKind.post,
          id: 'mine-${me.id}-1',
        ),
      },
    );
    _of(me).insert(0, n);
    final json = n.toJson();
    push?.simulateArrival(json);
    return json;
  }

  @override
  Future<NotificationPageModel> fetchPage(
    PersonRef me, {
    String? cursor,
  }) async {
    await _wait(fail: failLoads || (failMore && cursor != null));
    final all = _of(me);
    final start = cursor == null ? 0 : int.parse(cursor);
    final end = (start + pageSize).clamp(0, all.length);
    return NotificationPageModel(
      items: all.sublist(start.clamp(0, all.length), end),
      nextCursor: end < all.length ? '$end' : null,
      unreadCount: all.where((n) => !n.read).length,
    );
  }

  @override
  Future<int> fetchUnreadCount(PersonRef me) async {
    await _wait(fail: failLoads);
    return _of(me).where((n) => !n.read).length;
  }

  @override
  Future<void> markRead(String id, PersonRef me) async {
    await _wait(fail: failSaves);
    final all = _of(me);
    final i = _index(all, id);
    all[i] = all[i].copyWith(read: true);
  }

  @override
  Future<void> markAllRead(PersonRef me) async {
    await _wait(fail: failSaves);
    final all = _of(me);
    for (var i = 0; i < all.length; i++) {
      all[i] = all[i].copyWith(read: true);
    }
  }

  final Map<String, NotificationModel> _trash = {};

  @override
  Future<void> delete(String id, PersonRef me) async {
    await _wait(fail: failSaves);
    final all = _of(me);
    _trash[id] = all.removeAt(_index(all, id));
  }

  @override
  Future<void> restore(String id, PersonRef me) async {
    await _wait(fail: failSaves);
    final n = _trash.remove(id);
    if (n == null) {
      throw const NotificationsException(NotificationsException.notFound);
    }
    _of(me)
      ..add(n)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> recordAnswer(
    String id,
    NotificationActionState state,
    PersonRef me,
  ) async {
    await _wait(fail: failSaves);
    final all = _of(me);
    final i = _index(all, id);
    final a = all[i].action;
    all[i] = all[i].copyWith(
      read: true,
      action: a == null
          ? null
          : NotificationActionModel(
              kind: a.kind,
              state: state,
              requestId: a.requestId,
            ),
    );
  }

  @override
  Future<void> registerDevice(
    DeviceRegistrationModel device,
    PersonRef me,
  ) async {
    await _wait(fail: failSaves);
    devices.add(device);
  }

  @override
  Future<List<ReminderModel>> fetchReminders(PersonRef me) async {
    await _wait(fail: failLoads);
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final event = today.add(const Duration(days: 3, hours: 6));
    final challengeEnd = today.add(const Duration(days: 4, hours: 23));
    ReminderModel r(
      String id,
      DateTime at,
      NotificationType type,
      NotificationTargetKind kind,
      String targetId,
      String name, {
      DateTime? eventAt,
    }) => ReminderModel(
      at: at,
      notification: NotificationModel(
        id: id,
        type: type,
        createdAt: at,
        target: NotificationTargetModel(kind: kind, id: targetId, name: name),
        eventAt: eventAt,
      ),
    );
    return [
      r(
        'rem-sesion-hoy',
        today.add(const Duration(hours: 18)),
        NotificationType.sessionToday,
        NotificationTargetKind.session,
        'sesion-hoy',
        'Tempo en bici',
      ),
      r(
        'rem-ev-alma',
        event.subtract(const Duration(days: 1)),
        NotificationType.eventReminder,
        NotificationTargetKind.event,
        'ev-alma',
        'Rodada ELSA x Ālma',
        eventAt: event,
      ),
      r(
        'rem-r-20',
        challengeEnd.subtract(const Duration(days: 2)),
        NotificationType.challengeEndingSoon,
        NotificationTargetKind.challenge,
        'r-20',
        'Rodar 20 km',
        eventAt: challengeEnd,
      ),
    ];
  }

  List<NotificationModel> _seed(PersonRef me) {
    final now = _now();
    DateTime mins(int m) => now.subtract(Duration(minutes: m));
    DateTime days(int d, [int h = 0]) =>
        now.subtract(Duration(days: d, hours: h));
    NotificationTargetModel t(
      NotificationTargetKind kind,
      String id, [
      String name = '',
      bool available = true,
    ]) => NotificationTargetModel(
      kind: kind,
      id: id,
      name: name,
      available: available,
    );
    const andres = NotificationActorModel(id: 'a-andres', name: 'Andrés Rojas');
    final myPost = 'mine-${me.id}-1';
    final alma = DateTime(now.year, now.month, now.day + 3, 6);

    return [
      NotificationModel(
        id: 'n-club-event',
        type: NotificationType.clubEventCreated,
        createdAt: mins(5),
        clubName: 'Club Gran Fondo',
        eventAt: alma,
        target: t(
          NotificationTargetKind.event,
          'ev-alma',
          'Rodada ELSA x Ālma',
        ),
      ),
      NotificationModel(
        id: inviteId,
        type: NotificationType.eventInvite,
        createdAt: mins(60),
        actor: andres,
        target: t(
          NotificationTargetKind.event,
          inviteEventId,
          'Subida a La Calera',
        ),
        action: const NotificationActionModel(
          kind: NotificationActionKind.eventInvite,
        ),
      ),
      NotificationModel(
        id: requestNotificationId,
        type: NotificationType.clubJoinRequest,
        createdAt: mins(120),
        actor: const NotificationActorModel(
          id: 'q-mejia',
          name: 'Carlos Mejía',
        ),
        target: t(
          NotificationTargetKind.club,
          caleraClubId,
          'Grupeta La Calera',
        ),
        action: const NotificationActionModel(
          kind: NotificationActionKind.clubRequest,
          requestId: requestId,
        ),
      ),
      NotificationModel(
        id: failRequestNotificationId,
        type: NotificationType.clubJoinRequest,
        createdAt: mins(180),
        actor: const NotificationActorModel(
          id: 'q-valentina',
          name: 'Valentina Cárdenas',
        ),
        target: t(
          NotificationTargetKind.club,
          caleraClubId,
          'Grupeta La Calera',
        ),
        action: const NotificationActionModel(
          kind: NotificationActionKind.clubRequest,
          requestId: failRequestId,
        ),
      ),
      NotificationModel(
        id: 'n-likes',
        type: NotificationType.postLiked,
        createdAt: mins(240),
        actor: const NotificationActorModel(id: 'a-ana', name: 'Ana Restrepo'),
        othersCount: 3,
        target: t(NotificationTargetKind.post, myPost),
      ),
      NotificationModel(
        id: 'n-coach',
        type: NotificationType.coachMessage,
        createdAt: mins(360),
        preview: 'Ayer rodaste fuerte: hoy te propongo bajar la intensidad.',
        target: t(NotificationTargetKind.coach, 'coach'),
      ),
      NotificationModel(
        id: 'n-session',
        type: NotificationType.sessionToday,
        createdAt: mins(420),
        read: true,
        target: t(
          NotificationTargetKind.session,
          'sesion-hoy',
          'Tempo en bici',
        ),
      ),
      NotificationModel(
        id: 'n-comment',
        type: NotificationType.postCommented,
        createdAt: days(1, 2),
        actor: const NotificationActorModel(id: 'a-rios', name: 'Carlos Ríos'),
        preview: '¡Qué buena salida! ¿A qué hora salieron?',
        target: t(NotificationTargetKind.post, myPost),
      ),
      NotificationModel(
        id: 'n-follower',
        type: NotificationType.newFollower,
        createdAt: days(1, 4),
        read: true,
        actor: const NotificationActorModel(
          id: 'a-valeria',
          name: 'Valeria Cano',
        ),
        target: t(NotificationTargetKind.athlete, 'a-valeria'),
      ),
      NotificationModel(
        id: 'n-goal',
        type: NotificationType.challengeGoalReached,
        createdAt: days(1, 6),
        read: true,
        target: t(
          NotificationTargetKind.challenge,
          'r-cumplido',
          'Rodar 50 km',
        ),
      ),
      NotificationModel(
        id: 'n-waitlist',
        type: NotificationType.eventWaitlistPromoted,
        createdAt: days(2),
        read: true,
        target: t(NotificationTargetKind.event, 'ev-espera', 'Fondo de la 80'),
      ),
      NotificationModel(
        id: 'n-registered',
        type: NotificationType.eventRegistered,
        createdAt: days(2, 3),
        read: true,
        eventAt: alma,
        target: t(
          NotificationTargetKind.event,
          'ev-alma',
          'Rodada ELSA x Ālma',
        ),
      ),
      NotificationModel(
        id: 'n-cancelled',
        type: NotificationType.eventCancelled,
        createdAt: days(2, 5),
        read: true,
        target: t(
          NotificationTargetKind.event,
          'ev-cancelado',
          'Vuelta al Embalse',
        ),
      ),
      NotificationModel(
        id: 'n-role',
        type: NotificationType.clubRoleChanged,
        createdAt: days(3),
        read: true,
        admin: true,
        target: t(
          NotificationTargetKind.club,
          'c-sabana',
          'Club Ciclístico Sabana',
        ),
      ),
      NotificationModel(
        id: 'n-accepted',
        type: NotificationType.clubRequestAccepted,
        createdAt: days(3, 4),
        read: true,
        target: t(NotificationTargetKind.club, 'c-elsa', 'Elsa Club'),
      ),
      NotificationModel(
        id: 'n-chat',
        type: NotificationType.clubMessage,
        createdAt: days(4),
        read: true,
        actor: andres,
        preview: '¿Quién se apunta el sábado a La Calera?',
        target: t(NotificationTargetKind.clubChat, 'c-elsa', 'Elsa Club'),
      ),
      NotificationModel(
        id: 'n-started',
        type: NotificationType.challengeStarted,
        createdAt: days(5),
        read: true,
        target: t(NotificationTargetKind.challenge, 'r-100', 'Rodar 100 km'),
      ),
      NotificationModel(
        id: 'n-ending',
        type: NotificationType.challengeEndingSoon,
        createdAt: days(5, 3),
        read: true,
        eventAt: DateTime(now.year, now.month, now.day + 4, 23),
        target: t(NotificationTargetKind.challenge, 'r-20', 'Rodar 20 km'),
      ),
      NotificationModel(
        id: 'n-club-challenge',
        type: NotificationType.clubChallengeCreated,
        createdAt: days(6),
        read: true,
        clubName: 'Elsa Club',
        target: t(
          NotificationTargetKind.challenge,
          'h-desnivel',
          '20.000 m de desnivel',
        ),
      ),
      NotificationModel(
        id: 'n-reminder',
        type: NotificationType.eventReminder,
        createdAt: days(6, 4),
        read: true,
        eventAt: alma,
        target: t(
          NotificationTargetKind.event,
          'ev-alma',
          'Rodada ELSA x Ālma',
        ),
      ),
      NotificationModel(
        id: deletedId,
        type: NotificationType.postLiked,
        createdAt: days(8),
        read: true,
        actor: const NotificationActorModel(
          id: 'a-mejia',
          name: 'Carlos Mejía',
        ),
        target: t(NotificationTargetKind.post, deletedPostId, '', false),
      ),
      NotificationModel(
        id: 'n-gone-club',
        type: NotificationType.clubMessage,
        createdAt: days(10),
        read: true,
        actor: andres,
        preview: 'Nos vemos en la próxima.',
        target: t(
          NotificationTargetKind.clubChat,
          goneClubId,
          'Ruta 40',
          false,
        ),
      ),
      NotificationModel(
        id: 'n-invite-fail',
        type: NotificationType.eventInvite,
        createdAt: days(12),
        actor: andres,
        target: t(
          NotificationTargetKind.event,
          failInviteEventId,
          'Rodadores del Norte',
        ),
        read: true,
        action: const NotificationActionModel(
          kind: NotificationActionKind.eventInvite,
        ),
      ),
    ];
  }
}
