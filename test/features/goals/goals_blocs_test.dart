import 'package:app_elsa_360/features/goals/domain/entities/goal_failure.dart';
import 'package:app_elsa_360/features/goals/domain/entities/race_plan.dart';
import 'package:app_elsa_360/features/goals/domain/entities/race_route.dart';
import 'package:app_elsa_360/features/goals/domain/entities/ranking.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/goals/domain/entities/subscription.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/change_race_date.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/create_goal.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/find_similar_goals.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/generate_race_plan.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_athlete_weight.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_current_plan.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_goal.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_goal_ranking.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_race_plan.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_session.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_subscription_tier.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_week_sessions.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/import_gpx.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/join_goal.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/mark_session_done.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/regenerate_race_plan.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/reschedule_session.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/save_own_race.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/search_goals.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/search_race_routes.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/send_session_to_device.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/skip_session.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/start_premium.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/undo_session_done.dart';
import 'package:app_elsa_360/features/goals/domain/validators/goal_validators.dart';
import 'package:app_elsa_360/features/goals/presentation/bloc/goal_detail/goal_detail_bloc.dart';
import 'package:app_elsa_360/features/goals/presentation/bloc/goal_gate/goal_gate_bloc.dart';
import 'package:app_elsa_360/features/goals/presentation/bloc/own_race/own_race_bloc.dart';
import 'package:app_elsa_360/features/goals/presentation/bloc/race_plan/race_plan_bloc.dart';
import 'package:app_elsa_360/features/goals/presentation/bloc/race_plan_setup/race_plan_setup_bloc.dart';
import 'package:app_elsa_360/features/goals/presentation/bloc/session_detail/session_detail_bloc.dart';
import 'package:app_elsa_360/features/goals/presentation/bloc/week_sessions/week_sessions_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goals_test_helpers.dart';

void main() {
  late GoalsWorld w;
  setUp(() => w = GoalsWorld());

  GenerateRacePlan generate() =>
      GenerateRacePlan(w.repository, latency: Duration.zero);

  group('GoalGateBloc', () {
    GoalGateBloc build() => GoalGateBloc(
      searchGoals: SearchGoals(w.repository),
      findSimilarGoals: FindSimilarGoals(w.repository),
      createGoal: CreateGoal(w.repository),
      importGpx: ImportGpx(w.repository),
      now: () => testNow,
    );

    test('busca, elige y continúa', () async {
      final bloc = build();
      var wait = until(bloc.stream, (s) => s.status == GoalGateStatus.ready);
      bloc.add(const GoalGateStarted());
      expect((await wait).results.length, 5);

      wait = until(
        bloc.stream,
        (s) => s.status == GoalGateStatus.ready && s.query == 'marat',
      );
      bloc.add(const GoalGateQueryChanged('marat'));
      final found = await wait;
      final medellin = found.results.firstWhere((g) => g.id == 'g-medellin');

      bloc.add(GoalGateGoalSelected(medellin));
      final chosen = until(bloc.stream, (s) => s.chosen != null);
      bloc.add(const GoalGateContinuePressed());
      expect((await chosen).chosen!.id, 'g-medellin');
      await bloc.close();
    });

    test('sin resultados ofrece crear; valida y crea con GPX', () async {
      final bloc = build();
      var wait = until(bloc.stream, (s) => s.noResults);
      bloc.add(const GoalGateQueryChanged('Maratón de Guatapé'));
      await wait;

      wait = until(bloc.stream, (s) => s.similar.isNotEmpty);
      bloc.add(const GoalGateCreateRequested());
      final create = await wait;
      expect(create.view, GoalGateView.create);
      expect(create.name, 'Maratón de Guatapé');

      wait = until(bloc.stream, (s) => s.showErrors);
      bloc.add(const GoalGateCreateSubmitted());
      final errors = await wait;
      expect(errors.errorOf(NewGoalField.date), GoalError.required);
      expect(errors.errorOf(NewGoalField.city), GoalError.required);

      w.gpx.next = pickedGpx();
      wait = until(bloc.stream, (s) => s.route != null);
      bloc.add(const GoalGateGpxRequested());
      await wait;

      bloc
        ..add(GoalGateDateChanged(DateTime(2027, 3, 14)))
        ..add(const GoalGateDistanceChanged('42'))
        ..add(const GoalGateCityChanged('Guatapé, Antioquia'));
      final chosen = until(bloc.stream, (s) => s.chosen != null);
      bloc.add(const GoalGateCreateSubmitted());
      final goal = (await chosen).chosen!;
      expect(goal.name, 'Maratón de Guatapé');
      expect(goal.hasGpx, isTrue);
      await bloc.close();
    });

    test('409: vuelve a la lista con el aviso', () async {
      final bloc = build();
      var wait = until(bloc.stream, (s) => s.status == GoalGateStatus.ready);
      bloc.add(const GoalGateQueryChanged('Maratón de Medellín'));
      await wait;
      bloc
        ..add(const GoalGateCreateRequested())
        ..add(GoalGateDateChanged(DateTime(2027, 9, 6)))
        ..add(const GoalGateDistanceChanged('42'))
        ..add(const GoalGateCityChanged('Medellín'));
      wait = until(bloc.stream, (s) => s.alreadyInCatalog);
      bloc.add(const GoalGateCreateSubmitted());
      expect((await wait).view, GoalGateView.search);
      await bloc.close();
    });
  });

  group('GoalDetailBloc', () {
    GoalDetailBloc build() => GoalDetailBloc(
      getGoal: GetGoal(w.repository),
      getGoalRanking: GetGoalRanking(w.repository),
      getCurrentPlan: GetCurrentPlan(w.repository),
      joinGoal: JoinGoal(w.repository),
      now: () => testNow,
    );

    test('carga, ranking por métrica y unirse avisando el reemplazo', () async {
      final bloc = build();
      var wait = until(bloc.stream, (s) => s.status == GoalDetailStatus.ready);
      bloc.add(const GoalDetailStarted('g-medellin'));
      final ready = await wait;
      expect(ready.goal!.name, 'Maratón de Medellín');
      expect(ready.daysLeft, 270);
      expect(ready.needsReplaceConfirmation, isTrue);

      wait = until(bloc.stream, (s) => s.rankingStatus == RankingStatus.ready);
      bloc.add(const GoalDetailTabChanged(GoalDetailTab.ranking));
      expect((await wait).ranking!.entries.first.value, 182);

      wait = until(
        bloc.stream,
        (s) =>
            s.metric == RankingMetric.elevation &&
            s.rankingStatus == RankingStatus.ready,
      );
      bloc.add(const GoalDetailMetricChanged(RankingMetric.elevation));
      expect((await wait).ranking!.entries.first.name, 'Andrés Rojas');

      wait = until(bloc.stream, (s) => s.join == GoalJoinStatus.confirming);
      bloc.add(const GoalDetailJoinPressed());
      await wait;
      wait = until(bloc.stream, (s) => s.join == GoalJoinStatus.idle);
      bloc.add(const GoalDetailJoinCancelled());
      await wait;

      bloc.add(const GoalDetailJoinPressed());
      wait = until(bloc.stream, (s) => s.join == GoalJoinStatus.joined);
      bloc.add(const GoalDetailJoinConfirmed());
      expect((await wait).goal!.joined, isTrue);
      await bloc.close();
    });

    test(
      'sin plan actual se une directo; objetivo inexistente falla',
      () async {
        w.athlete.currentPlanName = null;
        final bloc = build();
        var wait = until(
          bloc.stream,
          (s) => s.status == GoalDetailStatus.ready,
        );
        bloc.add(const GoalDetailStarted('g-bogota'));
        await wait;
        wait = until(bloc.stream, (s) => s.join == GoalJoinStatus.joined);
        bloc.add(const GoalDetailJoinPressed());
        await wait;

        wait = until(bloc.stream, (s) => s.status == GoalDetailStatus.failure);
        bloc.add(const GoalDetailStarted('no-existe'));
        expect(
          (await wait).failure,
          const GoalFailure(GoalFailureType.loadFailed),
        );
        await bloc.close();
      },
    );
  });

  group('OwnRaceBloc', () {
    OwnRaceBloc build() => OwnRaceBloc(
      searchRaceRoutes: SearchRaceRoutes(w.repository),
      importGpx: ImportGpx(w.repository),
      saveOwnRace: SaveOwnRace(w.repository),
      generateRacePlan: generate(),
      getAthleteWeight: GetAthleteWeight(w.repository),
      now: () => testNow,
    );

    test('buscar ruta sin nombre marca solo el nombre', () async {
      final bloc = build();
      final wait = until(bloc.stream, (s) => s.showNameError);
      bloc.add(const OwnRaceRouteSearchRequested());
      final s = await wait;
      expect(s.errorOf(OwnRaceField.name), GoalError.required);
      expect(s.errorOf(OwnRaceField.distance), isNull);
      await bloc.close();
    });

    test(
      'rutas propuestas: elegir una llena la distancia; guarda y genera',
      () async {
        final bloc = build();
        bloc.add(const OwnRaceNameChanged('Gran Fondo Oriente'));
        var wait = until(
          bloc.stream,
          (s) => s.routeSearch == RouteSearchStatus.found,
        );
        bloc.add(const OwnRaceRouteSearchRequested());
        final found = await wait;
        expect(found.routes.length, 2);

        wait = until(bloc.stream, (s) => s.route != null);
        bloc.add(OwnRaceRouteSelected(found.routes.last));
        expect((await wait).distance, '80');

        bloc
          ..add(OwnRaceDateChanged(DateTime(2027, 8, 15)))
          ..add(const OwnRaceStartTimeChanged('06:00'));
        final generating = until(bloc.stream, (s) => s.isGenerating);
        final saved = until(
          bloc.stream,
          (s) => s.status == OwnRaceStatus.saved,
        );
        bloc.add(const OwnRaceSubmitted());
        await generating;
        final done = await saved;
        expect(done.saved!.goal.distanceKm, 80);
        expect(
          (await GetRacePlan(w.repository)(done.saved!.goal.id))
              .fold((p) => p.distanceKm, (_) => null),
          80,
        );
        await bloc.close();
      },
    );

    test('no encontrada pide desnivel; etapas no deja guardar', () async {
      final bloc = build();
      bloc.add(const OwnRaceNameChanged('Carrera de mi barrio'));
      var wait = until(
        bloc.stream,
        (s) => s.routeSearch == RouteSearchStatus.notFound,
      );
      bloc.add(const OwnRaceRouteSearchRequested());
      expect((await wait).asksElevation, isTrue);

      bloc
        ..add(OwnRaceDateChanged(DateTime(2027, 8, 15)))
        ..add(const OwnRaceDistanceChanged('21'))
        ..add(const OwnRaceStartTimeChanged('07:30'));
      wait = until(bloc.stream, (s) => s.showErrors);
      bloc.add(const OwnRaceSubmitted());
      expect((await wait).errorOf(OwnRaceField.elevation), GoalError.required);

      bloc.add(const OwnRaceNameChanged('Vuelta por etapas'));
      wait = until(bloc.stream, (s) => s.isUnsupported);
      bloc.add(const OwnRaceRouteSearchRequested());
      expect((await wait).isValid, isFalse);
      await bloc.close();
    });

    test('GPX: actividad, sin altimetría y rechazado', () async {
      final bloc = build();
      w.gpx.next = pickedGpx(timed: true);
      var wait = until(bloc.stream, (s) => s.gpx != null);
      bloc.add(const OwnRaceGpxRequested());
      final activity = await wait;
      expect(activity.gpx!.source, GpxSource.activity);
      expect(activity.distance, isNotEmpty);

      w.gpx.next = pickedGpx(elevation: false);
      wait = until(bloc.stream, (s) => s.gpx?.route.hasProfile == false);
      bloc.add(const OwnRaceGpxRequested());
      await wait;

      w.gpx.next = pickedGpx().copyAsInvalid();
      wait = until(bloc.stream, (s) => s.gpxFailure != null);
      bloc.add(const OwnRaceGpxRequested());
      expect(
        (await wait).gpxFailure,
        const GoalFailure(GoalFailureType.gpxInvalid),
      );
      await bloc.close();
    });
  });

  group('RacePlanSetupBloc', () {
    RacePlanSetupBloc build() => RacePlanSetupBloc(
      getGoal: GetGoal(w.repository),
      getAthleteWeight: GetAthleteWeight(w.repository),
      importGpx: ImportGpx(w.repository),
      generateRacePlan: generate(),
    );

    test('sin GPX usa el patrón; pide peso y genera', () async {
      w.athlete.weightKg = null;
      final bloc = build();
      var wait = until(
        bloc.stream,
        (s) => s.status == RacePlanSetupStatus.ready,
      );
      bloc.add(const RacePlanSetupStarted('g-media-medellin'));
      final ready = await wait;
      expect(ready.route, isNull);
      expect(ready.weightKg, isNull);

      wait = until(bloc.stream, (s) => s.showErrors);
      bloc.add(const RacePlanSetupSubmitted());
      expect((await wait).weightError, GoalError.required);

      w.gpx.next = pickedGpx();
      wait = until(bloc.stream, (s) => s.gpx != null);
      bloc.add(const RacePlanSetupGpxRequested());
      expect((await wait).route, isNotNull);

      bloc.add(const RacePlanSetupWeightChanged(68));
      wait = until(
        bloc.stream,
        (s) => s.status == RacePlanSetupStatus.generated,
      );
      bloc.add(const RacePlanSetupSubmitted());
      await wait;
      await bloc.close();
    });
  });

  group('RacePlanBloc', () {
    RacePlanBloc build({DateTime? now}) => RacePlanBloc(
      getRacePlan: GetRacePlan(w.repository),
      getSubscriptionTier: GetSubscriptionTier(w.repository),
      regenerateRacePlan: RegenerateRacePlan(w.repository),
      changeRaceDate: ChangeRaceDate(w.repository),
      startPremium: StartPremium(w.repository),
      now: () => now ?? testNow,
    );

    Future<void> seedPlan() =>
        generate()(const RacePlanRequest(goalId: 'g-medellin', weightKg: 68));

    test(
      'Free ve la vista previa; Premium, regenerar y cambiar fecha',
      () async {
        await seedPlan();
        final bloc = build();
        var wait = until(bloc.stream, (s) => s.status == RacePlanStatus.ready);
        bloc.add(const RacePlanStarted('g-medellin'));
        expect((await wait).isPremium, isFalse);

        wait = until(bloc.stream, (s) => s.isPremium && !s.isBusy);
        bloc.add(const RacePlanPremiumRequested());
        await wait;

        bloc.add(const RacePlanTabChanged(RacePlanTab.all));
        wait = until(
          bloc.stream,
          (s) => !s.isBusy && s.plan!.regenerationsLeft == 2,
        );
        bloc.add(const RacePlanRegeneratePressed());
        expect((await wait).tab, RacePlanTab.all);

        wait = until(
          bloc.stream,
          (s) => !s.isBusy && s.plan!.raceDate == DateTime(2027, 10, 4),
        );
        bloc.add(RacePlanDateSubmitted(DateTime(2027, 10, 4)));
        await wait;
        await bloc.close();
      },
    );

    test('«Carrera mañana» y sin plan falla la carga', () async {
      await seedPlan();
      final bloc = build(now: DateTime(2027, 9, 5, 8));
      var wait = until(bloc.stream, (s) => s.status == RacePlanStatus.ready);
      bloc.add(const RacePlanStarted('g-medellin'));
      expect((await wait).raceIsTomorrow, isTrue);

      wait = until(bloc.stream, (s) => s.status == RacePlanStatus.failure);
      bloc.add(const RacePlanStarted('g-bogota'));
      await wait;
      await bloc.close();
    });
  });

  group('SessionDetailBloc', () {
    SessionDetailBloc build() => SessionDetailBloc(
      getSession: GetSession(w.repository),
      getSubscriptionTier: GetSubscriptionTier(w.repository),
      markSessionDone: MarkSessionDone(w.repository),
      undoSessionDone: UndoSessionDone(w.repository),
      skipSession: SkipSession(w.repository),
      rescheduleSession: RescheduleSession(w.repository),
      sendSessionToDevice: SendSessionToDevice(w.repository),
      startPremium: StartPremium(w.repository),
      now: () => testNow,
    );

    test('saltada → hecha con aviso y deshacer', () async {
      final bloc = build();
      var wait = until(
        bloc.stream,
        (s) => s.status == SessionDetailStatus.ready,
      );
      bloc.add(const SessionDetailStarted('sesion-saltada'));
      expect((await wait).session!.status, SessionStatus.skipped);

      wait = until(bloc.stream, (s) => s.notice == SessionNotice.markedDone);
      bloc.add(const SessionMarkDonePressed());
      final done = await wait;
      expect(done.session!.status, SessionStatus.done);
      expect(done.canUndo, isTrue);

      wait = until(bloc.stream, (s) => s.notice == SessionNotice.undone);
      bloc.add(const SessionUndoPressed());
      expect((await wait).session!.status, SessionStatus.skipped);
      await bloc.close();
    });

    test('planeada: modo, enviar y mover con Premium', () async {
      final bloc = build();
      var wait = until(
        bloc.stream,
        (s) => s.status == SessionDetailStatus.ready,
      );
      bloc.add(const SessionDetailStarted('sesion-hoy'));
      final ready = await wait;
      expect(ready.mode, SessionMode.indoor);
      expect(ready.isPremium, isFalse);

      // Free: enviar pide Premium (ACT-005).
      wait = until(bloc.stream, (s) => s.failure != null);
      bloc.add(const SessionSendPressed());
      expect(
        (await wait).failure,
        const GoalFailure(GoalFailureType.premiumRequired),
      );

      final day = DateTime(2026, 12, 12);
      wait = until(bloc.stream, (s) => s.failure != null);
      bloc.add(SessionRescheduleSubmitted(day));
      expect(
        (await wait).failure,
        const GoalFailure(GoalFailureType.premiumRequired),
      );

      wait = until(bloc.stream, (s) => s.notice == SessionNotice.premium);
      bloc.add(const SessionPremiumRequested());
      expect((await wait).tier, SubscriptionTier.premium);

      bloc.add(const SessionModeChanged(SessionMode.outdoor));
      wait = until(bloc.stream, (s) => s.notice == SessionNotice.sent);
      bloc.add(const SessionSendPressed());
      expect((await wait).mode, SessionMode.outdoor);

      w.remote.failSend = true;
      wait = until(bloc.stream, (s) => s.notice == SessionNotice.sendFailed);
      bloc.add(const SessionSendPressed());
      await wait;

      wait = until(bloc.stream, (s) => s.notice == SessionNotice.moved);
      bloc.add(SessionRescheduleSubmitted(day));
      expect((await wait).session!.date, day);
      await bloc.close();
    });
  });

  test('WeekSessionsBloc carga la semana en orden', () async {
    final bloc = WeekSessionsBloc(
      getWeekSessions: GetWeekSessions(w.repository),
    );
    final wait = until(
      bloc.stream,
      (s) => s.status == WeekSessionsStatus.ready,
    );
    bloc.add(const WeekSessionsRequested());
    expect((await wait).sessions.map((s) => s.id), [
      'sesion-hecha',
      'sesion-saltada',
      'sesion-hoy',
      'sesion-manana',
    ]);
    await bloc.close();
  });
}
