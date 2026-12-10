import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/goals/domain/entities/goal.dart';
import 'package:app_elsa_360/features/goals/domain/entities/goal_failure.dart';
import 'package:app_elsa_360/features/goals/domain/entities/own_race.dart';
import 'package:app_elsa_360/features/goals/domain/entities/race_plan.dart';
import 'package:app_elsa_360/features/goals/domain/entities/race_route.dart';
import 'package:app_elsa_360/features/goals/domain/entities/ranking.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/goals/domain/entities/subscription.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/change_race_date.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/create_goal.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/find_similar_goals.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/generate_race_plan.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_current_plan.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_goal_ranking.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/import_gpx.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/join_goal.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/mark_session_done.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/regenerate_race_plan.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/reschedule_session.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/save_own_race.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/search_goals.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/search_race_routes.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/start_premium.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/undo_session_done.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goals_test_helpers.dart';

T ok<T>(Result<T> r) => (r as Ok<T>).value;
GoalFailureType fail<T>(Result<T> r) =>
    ((r as Err<T>).failure as GoalFailure).type;

void main() {
  late GoalsWorld w;
  setUp(() => w = GoalsWorld());

  group('catálogo', () {
    test('busca sin tildes y ordena por fecha; vacío trae todo', () async {
      final search = SearchGoals(w.repository);
      final all = ok(await search(''));
      expect(all.length, 5);
      expect(all.first.date.isBefore(all.last.date), isTrue);
      final hits = ok(await search('  medellin '));
      expect(
        hits.map((g) => g.id),
        containsAll(['g-medellin', 'g-media-medellin']),
      );
      expect(ok(await search('Guatapé del Norte')), isEmpty);
    });

    test('ranking: lleno, vacío y con estadísticas apagadas', () async {
      final ranking = GetGoalRanking(w.repository);
      final full = ok(
        await ranking(
          const GetGoalRankingParams('g-medellin', RankingMetric.distance),
        ),
      );
      expect(full.entries.first.name, 'Valentina Ríos');
      expect(full.entries.last.isMe, isTrue);
      expect(
        ok(
          await ranking(
            const GetGoalRankingParams(
              'g-media-medellin',
              RankingMetric.distance,
            ),
          ),
        ).isEmpty,
        isTrue,
      );
      final hidden = ok(
        await ranking(
          const GetGoalRankingParams('g-oriente', RankingMetric.elevation),
        ),
      );
      expect(hidden.statsHidden, isTrue);
      expect(hidden.entries.single.isMe, isTrue);
    });

    test(
      'el plan actual viene del onboarding y luego del objetivo unido',
      () async {
        final current = GetCurrentPlan(w.repository);
        expect(ok(await current(const NoParams()))!.name, 'Mantener la forma');
        final goal = ok(await JoinGoal(w.repository)('g-medellin'));
        expect(goal.joined, isTrue);
        expect(
          ok(await current(const NoParams()))!.name,
          'Maratón de Medellín',
        );
      },
    );

    test(
      'sugerencias parecidas y 409 si ya está en el catálogo ese año',
      () async {
        final similar = ok(
          await FindSimilarGoals(w.repository)('Maratón de Medellín'),
        );
        expect(similar.map((g) => g.id), contains('g-medellin'));

        final create = CreateGoal(w.repository);
        final dup = await create(
          NewGoal(
            name: 'Maratón de Medellín 2027',
            date: DateTime(2027, 9, 6),
            distanceKm: 42,
            city: 'Medellín',
          ),
        );
        expect(fail(dup), GoalFailureType.alreadyInCatalog);

        final created = ok(
          await create(
            NewGoal(
              name: '  Maratón de Guatapé ',
              date: DateTime(2027, 3, 14),
              distanceKm: 42,
              city: 'Guatapé, Antioquia',
            ),
          ),
        );
        expect(created.name, 'Maratón de Guatapé');
        expect(created.origin, GoalOrigin.athlete);
        expect(created.proposedBy, isNull);
      },
    );

    test('un fallo de red al cargar es loadFailed', () async {
      w.remote.failLoads = true;
      expect(
        fail(await SearchGoals(w.repository)('')),
        GoalFailureType.loadFailed,
      );
    });
  });

  group('GPX y rutas', () {
    test('importa, cancela o rechaza el GPX', () async {
      final import = ImportGpx(w.repository);
      expect(fail(await import(const NoParams())), GoalFailureType.cancelled);

      w.gpx.next = pickedGpx(timed: true);
      final activity = ok(await import(const NoParams()));
      expect(activity.source, GpxSource.activity);

      w.gpx.next = pickedGpx().copyAsInvalid();
      expect(fail(await import(const NoParams())), GoalFailureType.gpxInvalid);
    });

    test('rutas propuestas, no encontrada y no disponible', () async {
      final search = SearchRaceRoutes(w.repository);
      expect(ok(await search('Gran Fondo Oriente')).length, 2);
      expect(
        fail(await search('Carrera de mi barrio')),
        GoalFailureType.raceNotFound,
      );
      expect(
        fail(await search('Vuelta por etapas')),
        GoalFailureType.unsupportedFormat,
      );
    });
  });

  group('plan de carrera', () {
    test(
      'genera con la espera simulada; Medellín a 68 kg da 3 h 40 min',
      () async {
        final generate = GenerateRacePlan(w.repository, latency: Duration.zero);
        final plan = ok(
          await generate(
            const RacePlanRequest(goalId: 'g-medellin', weightKg: 68),
          ),
        );
        expect(plan.targetTime.inMinutes, 220);
        expect(plan.paceSeconds, 313);
        expect(plan.segments.map((x) => (x.fromKm, x.toKm, x.paceSeconds)), [
          (1, 10, 305),
          (11, 30, 315),
          (31, 42, 330),
        ]);
        expect(plan.milestones.map((m) => m.km), [21, 35]);
        expect(plan.kmPaces.length, 43);
        expect(plan.regenerationsLeft, RacePlan.maxRegenerations);
      },
    );

    test('regenerar gasta hasta agotar las 3', () async {
      await GenerateRacePlan(w.repository, latency: Duration.zero)(
        const RacePlanRequest(goalId: 'g-medellin', weightKg: 68),
      );
      final regenerate = RegenerateRacePlan(w.repository);
      for (var left = 2; left >= 0; left--) {
        expect(ok(await regenerate('g-medellin')).regenerationsLeft, left);
      }
      expect(
        fail(await regenerate('g-medellin')),
        GoalFailureType.quotaExhausted,
      );
    });

    test('cambiar la fecha recalcula el plan', () async {
      await GenerateRacePlan(w.repository, latency: Duration.zero)(
        const RacePlanRequest(goalId: 'g-medellin', weightKg: 68),
      );
      final plan = ok(
        await ChangeRaceDate(w.repository)(
          ChangeRaceDateParams('g-medellin', DateTime(2027, 10, 4)),
        ),
      );
      expect(plan.raceDate, DateTime(2027, 10, 4));
    });

    test(
      'mi propia carrera queda como evento con el plan 30 días antes',
      () async {
        final saved = ok(
          await SaveOwnRace(w.repository)(
            OwnRace(
              name: 'Maratón de Medellín',
              date: DateTime(2027, 8, 15),
              sport: GoalSport.running,
              distanceKm: 42.2,
              startTime: const RaceStartTime(6, 0),
            ),
          ),
        );
        expect(saved.goal.joined, isTrue);
        expect(saved.planOpensOn, DateTime(2027, 7, 16));
        expect(saved.weekTotal, 9.5);
      },
    );
  });

  group('sesiones', () {
    test('marcar como hecha y deshacer en 72 h', () async {
      final done = ok(await MarkSessionDone(w.repository)('sesion-saltada'));
      expect(done.status, SessionStatus.done);
      expect(done.canUndo(testNow), isTrue);
      final undone = ok(await UndoSessionDone(w.repository)('sesion-saltada'));
      expect(undone.status, SessionStatus.skipped);
    });

    test('pasadas 72 h ya no se deshace', () async {
      expect(
        fail(await UndoSessionDone(w.repository)('sesion-hecha')),
        GoalFailureType.saveFailed,
      );
    });

    test('mover una sesión es solo Premium', () async {
      final move = RescheduleSession(w.repository);
      final params = RescheduleSessionParams(
        'sesion-hoy',
        DateTime(2026, 12, 12),
      );
      expect(fail(await move(params)), GoalFailureType.premiumRequired);
      expect(
        ok(await StartPremium(w.repository)(const NoParams())),
        SubscriptionTier.premium,
      );
      expect(ok(await move(params)).date, DateTime(2026, 12, 12));
    });
  });
}
