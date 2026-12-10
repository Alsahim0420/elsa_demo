import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/goals/domain/entities/goal.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/goals/domain/entities/subscription.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_active_goal.dart';
import 'package:app_elsa_360/features/home/domain/entities/feed.dart';
import 'package:app_elsa_360/features/home/domain/entities/home_header.dart';
import 'package:app_elsa_360/features/home/domain/entities/training_snapshot.dart';
import 'package:app_elsa_360/features/home/domain/usecases/get_my_feed.dart';
import 'package:app_elsa_360/features/home/presentation/widgets/home_texts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_test_helpers.dart';

const s = AppStringsEs();

PlannedSession _session(
  String id,
  int dayOffset,
  int minutes,
  SessionStatus status,
) => PlannedSession(
  id: id,
  sport: GoalSport.running,
  date: DateTime(testNow.year, testNow.month, testNow.day + dayOffset),
  minutes: minutes,
  tss: 50,
  blocks: const [],
  status: status,
);

void main() {
  group('ActiveGoal', () {
    final goal = ActiveGoal(
      goal: Goal(
        id: 'g',
        name: 'Maratón de Medellín',
        sport: GoalSport.running,
        date: DateTime(2027, 9, 6),
        city: 'Medellín',
        distanceKm: 42.195,
      ),
      planStartedOn: DateTime(2026, 6, 1),
    );

    test('semanas que faltan y avance', () {
      expect(goal.weeksLeft(testNow), 38);
      expect(goal.progress(DateTime(2026, 6, 1)), 0);
      expect(goal.progress(DateTime(2027, 9, 6)), 1);
      expect(goal.progress(DateTime(2028)), 1);
      expect(goal.weeksLeft(DateTime(2028)), 0);
    });

    test(
      'GetActiveGoal: sin objetivo es null; al unirse empieza en 0 %',
      () async {
        final w = HomeWorld(activeGoalId: null);
        final get = GetActiveGoal(w.goalsRepository);
        final none = await get(const NoParams());
        expect((none as Ok<ActiveGoal?>).value, isNull);

        await w.goalsRepository.joinGoal('g-bogota');
        final active =
            ((await get(const NoParams())) as Ok<ActiveGoal?>).value!;
        expect(active.goal.id, 'g-bogota');
        expect(active.progress(testNow), 0);
      },
    );
  });

  test('avance de la semana: minutos hechos sobre el total', () {
    expect(TrainingSnapshot.weekProgressOf(const []), 0);
    expect(
      TrainingSnapshot.weekProgressOf([
        _session('a', -1, 40, SessionStatus.done),
        _session('b', 0, 60, SessionStatus.planned),
      ]),
      0.4,
    );
  });

  test('MI FEED: planeadas desde hoy y hechas, sin las saltadas', () async {
    final week = [
      _session('vieja', -2, 30, SessionStatus.planned),
      _session('hecha', -1, 30, SessionStatus.done),
      _session('saltada', -1, 30, SessionStatus.skipped),
      _session('hoy', 0, 30, SessionStatus.planned),
    ];
    final feed = MyFeed.fromWeek(week, testNow);
    expect(feed.planned.map((x) => x.id), ['hoy']);
    expect(feed.done.map((x) => x.id), ['hecha']);
    expect(const MyFeed().isEmpty, isTrue);

    final w = HomeWorld();
    final mine = await GetMyFeed(w.getWeekSessions)(testNow);
    expect((mine as Ok<MyFeed>).value.planned, hasLength(2));
  });

  test('barra superior: Free manda sobre el periodo de Premium', () async {
    final free = HomeWorld(tier: SubscriptionTier.free);
    final r = await free.getHomeHeader(const NoParams());
    expect((r as Ok<HomeHeader>).value.plan.kind, PlanBadgeKind.free);

    final renewing = HomeWorld()
      ..home.premiumPeriod = PremiumPeriod.renewing
      ..home.unreadNotifications = 12;
    final h = (await renewing.getHomeHeader(
      const NoParams(),
    ) as Ok<HomeHeader>).value;
    expect(h.plan.kind, PlanBadgeKind.renewing);
    expect(h.unreadNotifications, 12);
  });

  test('textos con datos', () {
    expect(
      s.planBadgeLabel(const PlanBadge(PlanBadgeKind.free)),
      'Quiero ser Premium',
    );
    expect(
      s.planBadgeLabel(const PlanBadge(PlanBadgeKind.trial, daysLeft: 5)),
      '5 días Premium',
    );
    expect(s.planBadgeLabel(const PlanBadge(PlanBadgeKind.premium)), 'PREMIUM');
    expect(
      s.planBadgeLabel(const PlanBadge(PlanBadgeKind.renewing, daysLeft: 5)),
      'Renueva en 5 días',
    );
    expect(s.homeCountdown(39, DateTime(2027, 9, 6)), '39 sem · 6 sept 2027');
    expect(s.homeWeekProgress(0.4), '40% de la semana');
    expect(s.homeEventBody(12), 'Próximo evento con tu comunidad · en 12 días');
    expect(s.homeEventIn(1), 'mañana');
    expect(s.homeFeedSocialCount(4), 'FEED SOCIAL · 4');
    expect(s.homeFeedSocialCount(0), 'FEED SOCIAL');
    expect(s.homeSessionDate(DateTime(2026, 12, 4)), 'vie 4 dic');
    expect(s.homeDate(DateTime(2026, 12, 4)), 'viernes · 4 dic');
  });
}
