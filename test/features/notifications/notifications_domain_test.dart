import 'package:app_elsa_360/app/router/app_redirect.dart';
import 'package:app_elsa_360/features/auth/domain/entities/auth_session.dart';
import 'package:app_elsa_360/features/notifications/data/models/notification_models.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/app_notification.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/notification_destination.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/push_permission.dart';
import 'package:app_elsa_360/features/notifications/domain/services/notification_grouping.dart';
import 'package:app_elsa_360/features/notifications/domain/services/notification_router.dart';
import 'package:app_elsa_360/features/notifications/domain/services/notification_rules.dart';
import 'package:app_elsa_360/features/notifications/domain/validators/quiet_hours_validator.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/onboarding_progress.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reloj fijo: miércoles 16 de diciembre de 2026, 9:00 (hora local).
final _now = DateTime(2026, 12, 16, 9);

AppNotification _n(
  NotificationType type,
  NotificationTargetKind kind, {
  String id = 'x',
  String target = 't-1',
  bool available = true,
  DateTime? at,
}) => AppNotification(
  id: id,
  type: type,
  createdAt: at ?? _now,
  target: NotificationTarget(
    kind: kind,
    id: target,
    name: 'Nombre',
    available: available,
  ),
);

/// El tipo con su clase de destino: el inventario de la guía.
final _inventory = <NotificationType, (NotificationTargetKind, Type)>{
  NotificationType.postLiked: (NotificationTargetKind.post, OpenPost),
  NotificationType.postCommented: (NotificationTargetKind.post, OpenPost),
  NotificationType.newFollower: (NotificationTargetKind.athlete, OpenAthlete),
  NotificationType.clubJoinRequest: (NotificationTargetKind.club, OpenClub),
  NotificationType.clubRequestAccepted: (NotificationTargetKind.club, OpenClub),
  NotificationType.clubRoleChanged: (NotificationTargetKind.club, OpenClub),
  NotificationType.clubMessage: (NotificationTargetKind.clubChat, OpenClubChat),
  NotificationType.clubEventCreated: (NotificationTargetKind.event, OpenEvent),
  NotificationType.eventInvite: (NotificationTargetKind.event, OpenEvent),
  NotificationType.eventRegistered: (NotificationTargetKind.event, OpenEvent),
  NotificationType.eventWaitlistPromoted: (
    NotificationTargetKind.event,
    OpenEvent,
  ),
  NotificationType.eventCancelled: (NotificationTargetKind.event, OpenEvent),
  NotificationType.eventReminder: (NotificationTargetKind.event, OpenEvent),
  NotificationType.challengeStarted: (
    NotificationTargetKind.challenge,
    OpenChallenge,
  ),
  NotificationType.challengeEndingSoon: (
    NotificationTargetKind.challenge,
    OpenChallenge,
  ),
  NotificationType.challengeGoalReached: (
    NotificationTargetKind.challenge,
    OpenChallenge,
  ),
  NotificationType.clubChallengeCreated: (
    NotificationTargetKind.challenge,
    OpenChallenge,
  ),
  NotificationType.sessionToday: (NotificationTargetKind.session, OpenSession),
  NotificationType.coachMessage: (NotificationTargetKind.coach, OpenCoach),
  NotificationType.proTrialEnding: (NotificationTargetKind.plan, OpenMyPlan),
  NotificationType.proPaymentConfirmed: (
    NotificationTargetKind.plan,
    OpenMyPlan,
  ),
  NotificationType.proRenewalFailed: (NotificationTargetKind.plan, OpenMyPlan),
  NotificationType.clubPointsExpiring: (
    NotificationTargetKind.clubPoints,
    OpenClubPoints,
  ),
  NotificationType.clubLevelUp: (
    NotificationTargetKind.clubBenefits,
    OpenClubBenefits,
  ),
  NotificationType.clubOrderShipped: (NotificationTargetKind.order, OpenOrder),
  NotificationType.clubReturnApproved: (
    NotificationTargetKind.order,
    OpenOrder,
  ),
};

void main() {
  group('NotificationRouter', () {
    test('cada tipo lleva a su destino', () {
      expect(_inventory.keys.toSet(), NotificationType.values.toSet());
      for (final MapEntry(key: type, value: (kind, dest))
          in _inventory.entries) {
        final d = NotificationRouter.resolve(_n(type, kind));
        expect(d.runtimeType, dest, reason: '$type');
      }
    });

    test('los datos del destino salen de la notificación', () {
      final comment = NotificationRouter.resolve(
        _n(NotificationType.postCommented, NotificationTargetKind.post),
      );
      expect((comment as OpenPost).focusComment, isTrue);
      final like = NotificationRouter.resolve(
        _n(NotificationType.postLiked, NotificationTargetKind.post),
      );
      expect((like as OpenPost).focusComment, isFalse);
      expect(like.postId, 't-1');
      final club = NotificationRouter.resolve(
        _n(NotificationType.clubRoleChanged, NotificationTargetKind.club),
      );
      expect((club as OpenClub).name, 'Nombre');
    });

    test('lo que ya no está lleva a la sección de su categoría', () {
      const expected = {
        NotificationCategory.social: AppSection.home,
        NotificationCategory.clubs: AppSection.communityClubs,
        NotificationCategory.events: AppSection.communityEvents,
        NotificationCategory.challenges: AppSection.communityChallenges,
        NotificationCategory.training: AppSection.training,
        NotificationCategory.coach: AppSection.coach,
        NotificationCategory.account: AppSection.home,
      };
      for (final MapEntry(key: type, value: (kind, _)) in _inventory.entries) {
        final d = NotificationRouter.resolve(_n(type, kind, available: false));
        expect(d, isA<OpenSection>());
        d as OpenSection;
        expect(d.unavailable, isTrue);
        expect(d.section, expected[type.category], reason: '$type');
      }
    });

    test('al tocar sin sesión se guarda; con sesión se abre ya', () {
      final n = _n(NotificationType.eventInvite, NotificationTargetKind.event);
      final later = NotificationRouter.forLaunch(n, signedIn: false);
      expect(later, isA<GoAfterSignIn>());
      expect((later as GoAfterSignIn).destination, isA<OpenEvent>());
      expect(NotificationRouter.forLaunch(n, signedIn: true), isA<GoNow>());
    });

    test('solo se abre con la sesión completa y el onboarding hecho', () {
      for (final auth in AuthStatus.values) {
        for (final stage in OnboardingStage.values) {
          expect(
            canOpenDestination(auth, stage),
            auth == AuthStatus.authenticated && stage == OnboardingStage.done,
            reason: '$auth $stage',
          );
        }
      }
    });
  });

  group('NotificationGrouping', () {
    AppNotification at(DateTime d) =>
        _n(NotificationType.postLiked, NotificationTargetKind.post, at: d);

    test('hoy, ayer, esta semana y anteriores (por día, no por horas)', () {
      expect(
        NotificationGrouping.dayOf(DateTime(2026, 12, 16, 0, 1), _now),
        NotificationDay.today,
      );
      expect(
        NotificationGrouping.dayOf(DateTime(2026, 12, 15, 23, 59), _now),
        NotificationDay.yesterday,
      );
      expect(
        NotificationGrouping.dayOf(DateTime(2026, 12, 10), _now),
        NotificationDay.thisWeek,
      );
      expect(
        NotificationGrouping.dayOf(DateTime(2026, 12, 9), _now),
        NotificationDay.earlier,
      );
    });

    test('agrupa en orden sin repetir encabezados', () {
      final groups = NotificationGrouping.group([
        at(DateTime(2026, 12, 16, 8)),
        at(DateTime(2026, 12, 16, 7)),
        at(DateTime(2026, 12, 15, 20)),
        at(DateTime(2026, 12, 12)),
        at(DateTime(2026, 11, 1)),
      ], _now);
      expect(
        [for (final g in groups) g.day],
        [
          NotificationDay.today,
          NotificationDay.yesterday,
          NotificationDay.thisWeek,
          NotificationDay.earlier,
        ],
      );
      expect(groups.first.items, hasLength(2));
      expect(NotificationGrouping.group([], _now), isEmpty);
    });

    test('cuánto hace', () {
      Duration ago(DateTime d) => _now.difference(d);
      NotificationAge age(Duration d) =>
          NotificationGrouping.age(_now.subtract(d), _now);
      expect(age(const Duration(seconds: 30)).unit, AgeUnit.now);
      expect(
        age(const Duration(minutes: 5)),
        const NotificationAge(AgeUnit.minutes, 5),
      );
      expect(
        age(const Duration(hours: 2)),
        const NotificationAge(AgeUnit.hours, 2),
      );
      expect(
        age(const Duration(days: 3)),
        const NotificationAge(AgeUnit.days, 3),
      );
      expect(age(ago(DateTime(2026, 11, 1))).unit, AgeUnit.date);
    });
  });

  group('NotificationRules', () {
    const night = QuietHours(enabled: true); // 22:00 → 07:00
    DateTime h(int hour, [int minute = 0]) =>
        DateTime(2026, 12, 16, hour, minute);

    test('silencio que cruza la medianoche: incluye inicio, no final', () {
      expect(NotificationRules.isQuiet(night, h(22)), isTrue);
      expect(NotificationRules.isQuiet(night, h(23, 30)), isTrue);
      expect(NotificationRules.isQuiet(night, h(3)), isTrue);
      expect(NotificationRules.isQuiet(night, h(6, 59)), isTrue);
      expect(NotificationRules.isQuiet(night, h(7)), isFalse);
      expect(NotificationRules.isQuiet(night, h(21, 59)), isFalse);
    });

    test('silencio de día y apagado', () {
      const lunch = QuietHours(enabled: true, start: 12 * 60, end: 14 * 60);
      expect(NotificationRules.isQuiet(lunch, h(13)), isTrue);
      expect(NotificationRules.isQuiet(lunch, h(14)), isFalse);
      expect(NotificationRules.isQuiet(lunch, h(11, 59)), isFalse);
      expect(NotificationRules.isQuiet(const QuietHours(), h(23)), isFalse);
    });

    test('la siguiente hora permitida es el final del silencio', () {
      expect(
        NotificationRules.nextAllowed(night, h(23)),
        h(7).add(const Duration(days: 1)),
      );
      expect(NotificationRules.nextAllowed(night, h(3)), h(7));
      expect(NotificationRules.nextAllowed(night, h(12)), h(12));
    });

    test('el aviso respeta la categoría y el silencio', () {
      final like = _n(NotificationType.postLiked, NotificationTargetKind.post);
      const all = NotificationPrefs();
      expect(NotificationRules.shouldAlert(like, all, h(12)), isTrue);
      expect(
        NotificationRules.shouldAlert(
          like,
          const NotificationPrefs(social: false),
          h(12),
        ),
        isFalse,
      );
      expect(
        NotificationRules.shouldAlert(
          like,
          const NotificationPrefs(quietHours: night),
          h(23),
        ),
        isFalse,
      );
      for (final c in NotificationCategory.values) {
        expect(NotificationRules.enabled(all, c), isTrue);
      }
    });

    test('plan: quita categorías apagadas y lo pasado; corre el silencio', () {
      Reminder r(NotificationType type, DateTime at, String id) => Reminder(
        at: at,
        notification: _n(type, NotificationTargetKind.event, id: id),
      );
      final reminders = [
        r(NotificationType.sessionToday, h(18), 'sesion'),
        r(NotificationType.eventReminder, h(23), 'evento'),
        r(NotificationType.challengeEndingSoon, h(8), 'pasado'),
      ];
      final plan = NotificationRules.plan(
        reminders,
        const NotificationPrefs(quietHours: night),
        h(9),
      );
      expect([for (final p in plan) p.id], ['sesion', 'evento']);
      expect(plan.last.at, h(7).add(const Duration(days: 1)));

      final noTraining = NotificationRules.plan(
        reminders,
        const NotificationPrefs(trainingReminders: false),
        h(9),
      );
      expect([for (final p in noTraining) p.id], ['evento']);
    });
  });

  group('QuietHoursValidator', () {
    test('lee y escribe «HH:MM»', () {
      expect(QuietHoursValidator.parse('22:30'), 1350);
      expect(QuietHoursValidator.parse(' 7:05 '), 425);
      expect(QuietHoursValidator.parse('24:00'), isNull);
      expect(QuietHoursValidator.parse('12:60'), isNull);
      expect(QuietHoursValidator.parse('1230'), isNull);
      expect(QuietHoursValidator.parse(''), isNull);
      expect(QuietHoursValidator.format(425), '07:05');
      expect(QuietHoursValidator.time('ab'), QuietHoursError.invalidTime);
      expect(QuietHoursValidator.time('06:00'), isNull);
    });

    test('valida solo si está activo; no puede empezar y terminar igual', () {
      expect(
        QuietHoursValidator.validate(const QuietHours(start: 60, end: 60)),
        isNull,
      );
      expect(
        QuietHoursValidator.validate(
          const QuietHours(enabled: true, start: 60, end: 60),
        ),
        QuietHoursError.sameTime,
      );
      expect(
        QuietHoursValidator.validate(
          const QuietHours(enabled: true, start: -1),
        ),
        QuietHoursError.invalidTime,
      );
      expect(
        QuietHoursValidator.validate(const QuietHours(enabled: true)),
        isNull,
      );
    });
  });

  group('NotificationModel', () {
    test('ida y vuelta; un tipo desconocido se ignora', () {
      final n = AppNotification(
        id: 'n-1',
        type: NotificationType.clubJoinRequest,
        createdAt: DateTime.utc(2026, 12, 16, 14),
        target: const NotificationTarget(
          kind: NotificationTargetKind.club,
          id: 'c-calera',
          name: 'Grupeta La Calera',
        ),
        action: const NotificationAction(
          kind: NotificationActionKind.clubRequest,
          requestId: 'r-1',
        ),
      );
      final json = NotificationModel.fromEntity(n).toJson();
      final back = NotificationModel.fromJson(json).toEntity()!;
      expect(back.id, 'n-1');
      expect(back.type, NotificationType.clubJoinRequest);
      expect(back.target.name, 'Grupeta La Calera');
      expect(back.action?.requestId, 'r-1');
      expect(back.canAct, isTrue);

      final unknown = {...json, 'type': 'algoNuevo'};
      expect(NotificationModel.fromJson(unknown).toEntity(), isNull);
    });

    test('un destino desconocido queda no disponible', () {
      final json = NotificationModel.fromEntity(
        _n(NotificationType.postLiked, NotificationTargetKind.post),
      ).toJson();
      final target = {...(json['target'] as Map<String, dynamic>)};
      target['kind'] = 'algoNuevo';
      final n = NotificationModel.fromJson({...json, 'target': target})
          .toEntity()!;
      expect(n.target.available, isFalse);
      expect(NotificationRouter.resolve(n), isA<OpenSection>());
    });
  });
}
