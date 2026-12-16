import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/home/domain/entities/home_failure.dart';
import 'package:app_elsa_360/features/home/domain/entities/home_highlights.dart';
import 'package:app_elsa_360/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_test_helpers.dart';

bool _settled(HomeState s) => !s.anyLoading && !s.refreshing;

void main() {
  group('HomeBloc', () {
    test('carga entreno y destacados', () async {
      final w = HomeWorld();
      final bloc = w.homeBloc();
      final wait = until(bloc.stream, _settled);
      bloc.add(const HomeStarted());
      final s = await wait;

      final training = s.training!;
      expect(training.activeGoal!.goal.name, 'Maratón de Medellín');
      expect(training.activeGoal!.progress(testNow), closeTo(0.4, 0.01));
      expect(training.todaySession!.id, 'sesion-hoy');
      expect(training.isRestDay, isFalse);
      // 45 min hechos de 45 + 90 + 60 + 40.
      expect(training.weekProgress, closeTo(45 / 235, 0.001));

      expect(s.highlights!.event!.name, 'Gran Fondo Medellín');
      expect(s.highlights!.event!.daysUntil(testNow), 12);
      expect(s.showTrouble, isFalse);
      await bloc.close();
    });

    test('cuenta nueva: sin objetivo', () async {
      final w = HomeWorld(activeGoalId: null, pro: false);
      final bloc = w.homeBloc();
      final wait = until(bloc.stream, _settled);
      bloc.add(const HomeStarted());
      final s = await wait;

      expect(s.training!.hasGoal, isFalse);
      expect(s.training!.isRestDay, isFalse);
      await bloc.close();
    });

    test('día de descanso: con objetivo y sin sesión hoy', () async {
      final w = HomeWorld(restToday: true);
      final bloc = w.homeBloc();
      final wait = until(bloc.stream, _settled);
      bloc.add(const HomeStarted());
      final s = await wait;

      expect(s.training!.isRestDay, isTrue);
      expect(s.training!.todaySession, isNull);
      await bloc.close();
    });

    test('error parcial: falla el coach y lo demás se ve', () async {
      final w = HomeWorld()..home.failHighlights = true;
      final bloc = w.homeBloc();
      final wait = until(bloc.stream, _settled);
      bloc.add(const HomeStarted());
      final s = await wait;

      expect(s.highlightsStatus, HomeSectionStatus.failure);
      expect(s.highlights, isNull);
      expect(s.trainingStatus, HomeSectionStatus.ready);
      expect(s.showTrouble, isTrue);
      await bloc.close();
    });

    test('error total y refrescar lo arregla', () async {
      final w = HomeWorld()
        ..goals.failLoads = true
        ..home.failHighlights = true;
      final bloc = w.homeBloc();
      var wait = until(bloc.stream, _settled);
      bloc.add(const HomeStarted());
      var s = await wait;

      expect(s.trainingStatus, HomeSectionStatus.failure);
      expect(s.highlightsStatus, HomeSectionStatus.failure);
      expect(s.showTrouble, isTrue);

      w.goals.failLoads = false;
      w.home.failHighlights = false;
      final refreshing = until(bloc.stream, (s) => s.refreshing);
      wait = until(bloc.stream, (s) => _settled(s) && !s.anyFailure);
      bloc.add(const HomeRefreshed());
      expect((await refreshing).trainingStatus, HomeSectionStatus.loading);
      s = await wait;

      expect(s.training!.hasGoal, isTrue);
      expect(s.showTrouble, isFalse);
      await bloc.close();
    });

    test('refrescar sin conexión conserva lo que ya se veía', () async {
      final w = HomeWorld();
      final bloc = w.homeBloc();
      var wait = until(bloc.stream, _settled);
      bloc.add(const HomeStarted());
      await wait;

      w.goals.failLoads = true;
      w.home.failHighlights = true;
      final refreshing = until(bloc.stream, (s) => s.refreshing);
      wait = until(bloc.stream, (s) => !s.refreshing);
      bloc.add(const HomeRefreshed());
      await refreshing;
      final s = await wait;

      expect(s.trainingStatus, HomeSectionStatus.ready);
      expect(s.training!.activeGoal, isNotNull);
      expect(s.highlights!.coachMessage, isNotEmpty);
      await bloc.close();
    });

    test('demora: marca la carga lenta y se quita al terminar', () async {
      final w = HomeWorld(homeLatency: const Duration(milliseconds: 120));
      final bloc = w.homeBloc(slowAfter: const Duration(milliseconds: 20));
      final slow = until(bloc.stream, (s) => s.slow);
      final done = until(bloc.stream, (s) => _settled(s) && !s.slow);
      bloc.add(const HomeStarted());

      final s1 = await slow;
      expect(s1.anyLoading, isTrue);
      expect(s1.showTrouble, isTrue);
      final s2 = await done;
      expect(s2.slow, isFalse);
      expect(s2.showTrouble, isFalse);
      await bloc.close();
    });
  });

  group('repositorio de Inicio', () {
    test('sin conexión devuelve HomeFailure', () async {
      final w = HomeWorld()..home.failHighlights = true;
      final r = await w.homeRepository.getHighlights();
      expect(r, isA<Err<HomeHighlights>>());
      expect((r as Err).failure, const HomeFailure(HomeFailureType.loadFailed));
    });
  });
}
