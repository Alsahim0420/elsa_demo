import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/training/domain/entities/performance.dart';
import 'package:app_elsa_360/features/training/domain/entities/week_volume.dart';
import 'package:app_elsa_360/features/training/domain/validators/recovery_validators.dart';
import 'package:app_elsa_360/features/training/presentation/bloc/training_today/training_today_bloc.dart';
import 'package:app_elsa_360/features/training/presentation/bloc/training_week/training_week_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'training_test_helpers.dart';

void main() {
  group('TrainingTodayBloc', () {
    test('carga Hoy y el calendario de carga', () async {
      final bloc = TrainingWorld().todayBloc();
      final ready = until(bloc.stream, (s) => s.status == TrainingStatus.ready);
      bloc.add(const TrainingTodayStarted());
      final s = await ready;
      expect(s.overview?.todaySession?.id, 'sesion-hoy');
      expect(s.loadWeeks, hasLength(6));
      await bloc.close();
    });

    test('carrusel y semana abierta del calendario', () async {
      final bloc = TrainingWorld().todayBloc();
      final ready = until(bloc.stream, (s) => s.status == TrainingStatus.ready);
      bloc.add(const TrainingTodayStarted());
      await ready;

      final page = until(bloc.stream, (s) => s.carouselPage == 2);
      bloc.add(const TrainingCarouselPageChanged(2));
      await page;

      final open = until(bloc.stream, (s) => s.expandedWeek == testMonday);
      bloc.add(TrainingLoadWeekToggled(testMonday));
      await open;
      final closed = until(bloc.stream, (s) => s.expandedWeek == null);
      bloc.add(TrainingLoadWeekToggled(testMonday));
      await closed;
      await bloc.close();
    });

    test('error y «Reintentar»', () async {
      final w = TrainingWorld()..training.failPerformance = true;
      final bloc = w.todayBloc();
      final failed = until(
        bloc.stream,
        (s) => s.status == TrainingStatus.failure,
      );
      bloc.add(const TrainingTodayStarted());
      await failed;

      w.training.failPerformance = false;
      final ready = until(bloc.stream, (s) => s.status == TrainingStatus.ready);
      bloc.add(const TrainingTodayRetried());
      expect((await ready).overview, isNotNull);
      await bloc.close();
    });

    test('marcar la sesión como hecha actualiza Hoy sin recargar', () async {
      final w = TrainingWorld();
      final bloc = w.todayBloc();
      final ready = until(bloc.stream, (s) => s.status == TrainingStatus.ready);
      bloc.add(const TrainingTodayStarted());
      await ready;

      final updated = until(
        bloc.stream,
        (s) => s.overview?.todaySession?.status == SessionStatus.done,
      );
      await w.markSessionDone('sesion-hoy');
      final s = await updated;
      expect(s.status, TrainingStatus.ready);
      expect(s.loadWeeks[4].minutes, 45 + 60);
      await bloc.close();
    });

    test('sin dispositivo: pide métricas, valida y guarda', () async {
      final w = TrainingWorld(hasDevice: false);
      final bloc = w.todayBloc();
      final ready = until(bloc.stream, (s) => s.status == TrainingStatus.ready);
      bloc.add(const TrainingTodayStarted());
      expect((await ready).asksRecovery, isTrue);

      final errors = until(bloc.stream, (s) => s.showErrors);
      bloc.add(const TrainingRecoverySubmitted());
      final e = await errors;
      expect(e.sleepError, RecoveryError.required);
      expect(e.hrvError, RecoveryError.required);

      bloc
        ..add(const TrainingRecoveryFieldChanged(RecoveryField.sleep, '7,5'))
        ..add(const TrainingRecoveryFieldChanged(RecoveryField.restingHr, '52'))
        ..add(const TrainingRecoveryFieldChanged(RecoveryField.hrv, '300'));
      final invalid = until(bloc.stream, (s) => s.hrv == '300');
      expect((await invalid).hrvError, RecoveryError.hrvRange);

      final saved = until(
        bloc.stream,
        (s) => s.notice == TodayNotice.recoverySaved,
      );
      bloc
        ..add(const TrainingRecoveryFieldChanged(RecoveryField.hrv, '60'))
        ..add(const TrainingRecoverySubmitted());
      final s = await saved;
      expect(s.overview?.recovery.hasData, isTrue);
      expect(s.asksRecovery, isFalse);
      await bloc.close();
    });

    test(
      'guardar falla: aviso; «No las conozco» oculta el formulario',
      () async {
        final w = TrainingWorld(hasDevice: false)..training.failSave = true;
        final bloc = w.todayBloc();
        final ready = until(
          bloc.stream,
          (s) => s.status == TrainingStatus.ready,
        );
        bloc.add(const TrainingTodayStarted());
        await ready;

        final failed = until(
          bloc.stream,
          (s) => s.notice == TodayNotice.saveFailed,
        );
        bloc
          ..add(const TrainingRecoveryFieldChanged(RecoveryField.sleep, '7'))
          ..add(
            const TrainingRecoveryFieldChanged(RecoveryField.restingHr, '50'),
          )
          ..add(const TrainingRecoveryFieldChanged(RecoveryField.hrv, '60'))
          ..add(const TrainingRecoverySubmitted());
        expect((await failed).saving, isFalse);

        final dismissed = until(bloc.stream, (s) => s.recoveryDismissed);
        bloc.add(const TrainingRecoveryDismissed());
        expect((await dismissed).asksRecovery, isFalse);
        await bloc.close();
      },
    );
  });

  group('TrainingWeekBloc', () {
    Future<TrainingWeekBloc> started(TrainingWorld w) async {
      final bloc = w.weekBloc();
      final ready = until(
        bloc.stream,
        (s) =>
            s.status == TrainingStatus.ready &&
            s.trendStatus == TrainingStatus.ready,
      );
      bloc.add(const TrainingWeekStarted());
      await ready;
      return bloc;
    }

    test('carga la semana actual y la tendencia de 15 días', () async {
      final bloc = await started(TrainingWorld());
      final s = bloc.state;
      expect(s.weekStart, testMonday);
      expect(s.weekOffset, 0);
      expect(s.analysis?.volume.sessions, hasLength(4));
      expect(s.trend, hasLength(15));
      await bloc.close();
    });

    test('cambia de semana hasta 4 atrás y vuelve a «Esta semana»', () async {
      final bloc = await started(TrainingWorld());
      for (var i = 1; i <= 4; i++) {
        final moved = until(
          bloc.stream,
          (s) => s.weekOffset == -i && s.status == TrainingStatus.ready,
        );
        bloc.add(const TrainingWeekShifted(-1));
        await moved;
      }
      expect(bloc.state.canGoBack, isFalse);
      bloc.add(const TrainingWeekShifted(-1));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.weekOffset, -4);

      final back = until(
        bloc.stream,
        (s) => s.weekOffset == 0 && s.status == TrainingStatus.ready,
      );
      bloc.add(const TrainingCurrentWeekRequested());
      await back;
      await bloc.close();
    });

    test('semana futura: sin balance ni zonas', () async {
      final bloc = await started(TrainingWorld());
      final next = until(
        bloc.stream,
        (s) => s.weekOffset == 2 && s.status == TrainingStatus.ready,
      );
      bloc
        ..add(const TrainingWeekShifted(1))
        ..add(const TrainingWeekShifted(1));
      final s = await next;
      expect(s.analysis?.volume.isFuture, isTrue);
      expect(s.analysis?.balance, isNull);
      await bloc.close();
    });

    test('medida, fuente de zonas y periodo de la tendencia', () async {
      final bloc = await started(TrainingWorld());
      final metric = until(bloc.stream, (s) => s.metric == VolumeMetric.load);
      bloc.add(const TrainingVolumeMetricChanged(VolumeMetric.load));
      await metric;

      final zones = until(
        bloc.stream,
        (s) => s.zonesSource == ZonesSource.power,
      );
      bloc.add(const TrainingZonesSourceChanged(ZonesSource.power));
      await zones;

      final trend = until(
        bloc.stream,
        (s) =>
            s.range == TrendRange.days90 &&
            s.trendStatus == TrainingStatus.ready,
      );
      bloc.add(const TrainingTrendRangeChanged(TrendRange.days90));
      expect((await trend).trend, hasLength(90));
      await bloc.close();
    });

    test('omitir una sesión actualiza la semana sin recargar', () async {
      final w = TrainingWorld();
      final bloc = await started(w);
      expect(
        bloc.state.analysis!.volume.days(VolumeMetric.duration)[4].planned,
        40,
      );
      final updated = until(
        bloc.stream,
        (s) => s.analysis!.volume.days(VolumeMetric.duration)[4].missed == 40,
      );
      await w.skipSession('sesion-manana');
      expect((await updated).status, TrainingStatus.ready);
      await bloc.close();
    });

    test('error y «Reintentar»', () async {
      final w = TrainingWorld()..training.failZones = true;
      final bloc = w.weekBloc();
      final failed = until(
        bloc.stream,
        (s) => s.status == TrainingStatus.failure,
      );
      bloc.add(const TrainingWeekStarted());
      await failed;

      w.training.failZones = false;
      final ready = until(bloc.stream, (s) => s.status == TrainingStatus.ready);
      bloc.add(const TrainingWeekRetried());
      expect((await ready).analysis?.zones, isNotNull);
      await bloc.close();
    });
  });
}
