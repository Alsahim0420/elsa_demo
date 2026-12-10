import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/goals/domain/entities/goal.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_sessions_between.dart';
import 'package:app_elsa_360/features/training/domain/entities/performance.dart';
import 'package:app_elsa_360/features/training/domain/entities/recovery.dart';
import 'package:app_elsa_360/features/training/domain/entities/training_failure.dart';
import 'package:app_elsa_360/features/training/domain/entities/week_volume.dart';
import 'package:app_elsa_360/features/training/domain/usecases/get_performance_trend.dart';
import 'package:app_elsa_360/features/training/domain/usecases/get_week_analysis.dart';
import 'package:app_elsa_360/features/training/domain/validators/recovery_validators.dart';
import 'package:flutter_test/flutter_test.dart';

import 'training_test_helpers.dart';

T ok<T>(Result<T> r) => switch (r) {
  Ok(:final value) => value,
  Err(:final failure) => throw StateError('Err: $failure'),
};

PlannedSession session(
  String id,
  DateTime date, {
  int minutes = 60,
  SessionStatus status = SessionStatus.planned,
}) => PlannedSession(
  id: id,
  sport: GoalSport.running,
  date: date,
  minutes: minutes,
  tss: minutes,
  blocks: const [],
  distanceKm: minutes / 6,
  status: status,
);

void main() {
  group('RecoveryValidators', () {
    test('sueño: obligatorio, con coma o punto, de 0 a 24 h', () {
      expect(RecoveryValidators.sleep(''), RecoveryError.required);
      expect(RecoveryValidators.sleep('7,5'), isNull);
      expect(RecoveryValidators.sleep('7.5'), isNull);
      expect(RecoveryValidators.sleep('0'), RecoveryError.sleepRange);
      expect(RecoveryValidators.sleep('25'), RecoveryError.sleepRange);
      expect(RecoveryValidators.sleep('siete'), RecoveryError.sleepRange);
      expect(RecoveryValidators.parseHours(' 7,5 '), 7.5);
    });

    test('FC en reposo de 25 a 120 ppm y HRV de 5 a 250 ms', () {
      expect(RecoveryValidators.restingHr('58'), isNull);
      expect(RecoveryValidators.restingHr('24'), RecoveryError.restingHrRange);
      expect(RecoveryValidators.restingHr('121'), RecoveryError.restingHrRange);
      expect(RecoveryValidators.hrv('62'), isNull);
      expect(RecoveryValidators.hrv('4'), RecoveryError.hrvRange);
      expect(RecoveryValidators.hrv('251'), RecoveryError.hrvRange);
      expect(RecoveryValidators.hrv(' '), RecoveryError.required);
    });
  });

  group('entidades', () {
    test('ACWR por tramos', () {
      expect(AcwrBand.of(0.59), AcwrBand.low);
      expect(AcwrBand.of(1.0), AcwrBand.optimal);
      expect(AcwrBand.of(1.4), AcwrBand.high);
      expect(AcwrBand.of(1.6), AcwrBand.veryHigh);
    });

    test(
      'la métrica de recuperación sabe si está bajo, en o sobre el rango',
      () {
        RecoveryMetric m(double v) => RecoveryMetric(
          kind: RecoveryMetricKind.restingHr,
          value: v,
          min: 45,
          max: 55,
          source: null,
        );
        expect(m(40).position, RangePosition.below);
        expect(m(50).position, RangePosition.within);
        expect(m(58).position, RangePosition.above);
      },
    );

    test(
      'volumen: lo planeado de un día pasado o saltado es «no realizado»',
      () {
        final v = WeekVolume(
          weekStart: testMonday,
          today: DateTime(2026, 12, 10),
          sessions: [
            session('a', testMonday, minutes: 45, status: SessionStatus.done),
            session('b', DateTime(2026, 12, 8), minutes: 30),
            session(
              'c',
              DateTime(2026, 12, 9),
              minutes: 90,
              status: SessionStatus.skipped,
            ),
            session('d', DateTime(2026, 12, 10), minutes: 60),
          ],
        );
        final days = v.days(VolumeMetric.duration);
        expect(days, hasLength(7));
        expect(days[0].done, 45);
        expect(days[1].missed, 30);
        expect(days[2].missed, 90);
        expect(days[3].planned, 60);
        expect(days[4].isEmpty, isTrue);
        expect(v.done(VolumeMetric.duration), 45);
        expect(v.planned(VolumeMetric.duration), 225);
        expect(v.compliance(VolumeMetric.duration), closeTo(0.2, 0.001));
        expect(v.done(VolumeMetric.distance), closeTo(7.5, 0.001));
        expect(v.isCurrent, isTrue);
        expect(v.isFuture, isFalse);
      },
    );

    test('sin sesiones el cumplimiento es 0', () {
      final v = WeekVolume(weekStart: testMonday, today: testNow);
      expect(v.compliance(VolumeMetric.load), 0);
      expect(v.isEmpty, isTrue);
    });
  });

  group('objetivos para Entreno', () {
    test(
      'sesiones por rango: la semana de lunes a domingo, en orden',
      () async {
        final w = TrainingWorld();
        final week = ok(
          await w.getSessionsBetween(SessionRange.week(testMonday)),
        );
        expect(week.map((s) => s.id), [
          'sesion-hecha',
          'sesion-saltada',
          'sesion-hoy',
          'sesion-manana',
        ]);
        final past = ok(
          await w.getSessionsBetween(SessionRange.week(DateTime(2026, 11, 9))),
        );
        expect(past, hasLength(4));
      },
    );

    test(
      'omitir una sesión la marca y avisa por el flujo de cambios',
      () async {
        final w = TrainingWorld();
        final changed = w.watchSessionChanges().first;
        final r = ok(await w.skipSession('sesion-hoy'));
        expect(r.status, SessionStatus.skipped);
        expect((await changed).id, 'sesion-hoy');
      },
    );
  });

  group('casos de uso de Entreno', () {
    test(
      'Hoy: rendimiento de Penpot, ayer para las flechas y la sesión',
      () async {
        final o = ok(await TrainingWorld().getTodayOverview(testNow));
        expect(o.hasPlan, isTrue);
        expect(o.performance.fitness, 56);
        expect(o.performance.fatigue, 57);
        expect(o.performance.form, -1);
        expect(o.performance.acwr, 0.59);
        expect(o.performance.rampUp, 0);
        expect(o.performance.readiness, Readiness.optimal);
        expect(o.previousPerformance, isNotNull);
        expect(o.todaySession?.name, 'Tempo en bici');
        expect(o.todaySession?.mainZone, 3);
        expect(o.recovery.metrics, hasLength(3));
      },
    );

    test('Hoy sin plan y en día de descanso', () async {
      final noPlan = ok(
        await TrainingWorld(activeGoalId: null).getTodayOverview(testNow),
      );
      expect(noPlan.hasPlan, isFalse);
      expect(noPlan.todaySession, isNull);
      final rest = ok(
        await TrainingWorld(restToday: true).getTodayOverview(testNow),
      );
      expect(rest.todaySession, isNull);
    });

    test('Hoy falla si falla el rendimiento', () async {
      final w = TrainingWorld()..training.failPerformance = true;
      expect(
        await w.getTodayOverview(testNow),
        isA<Err<Object>>().having(
          (e) => e.failure,
          'failure',
          const TrainingFailure(TrainingFailureType.loadFailed),
        ),
      );
    });

    test(
      'calendario de carga: 4 semanas atrás, la actual y la siguiente',
      () async {
        final weeks = ok(await TrainingWorld().getLoadCalendar(testNow));
        expect(weeks, hasLength(6));
        expect(weeks.first.weekStart, DateTime(2026, 11, 9));
        final current = weeks[4];
        expect(current.current, isTrue);
        expect(current.weekStart, testMonday);
        expect(current.minutes, 45);
        expect(current.sessionsOn(3).single.id, 'sesion-hoy');
        final next = weeks.last;
        expect(next.planned, isTrue);
        expect(next.minutes, greaterThan(0));
        expect(weeks[3].planned, isFalse);
        expect(weeks[3].tss, greaterThan(0));
      },
    );

    test('calendario sin plan: solo la semana actual, vacía', () async {
      final weeks = ok(
        await TrainingWorld(activeGoalId: null).getLoadCalendar(testNow),
      );
      expect(weeks, hasLength(1));
      expect(weeks.single.current, isTrue);
      expect(weeks.single.minutes, 0);
    });

    test(
      'semana: volumen, balance, serie y zonas; futura sin balance',
      () async {
        final w = TrainingWorld();
        final now = ok(
          await w.getWeekAnalysis(
            WeekQuery(weekStart: testMonday, today: testNow),
          ),
        );
        expect(now.volume.sessions, hasLength(4));
        expect(now.balance?.fitness, 56);
        expect(now.balanceSeries, hasLength(4));
        expect(now.zones?.maxHr, 192);
        expect(
          now.zones?.zones.map((z) => z.share).reduce((a, b) => a + b),
          closeTo(1, 0.001),
        );

        final future = ok(
          await w.getWeekAnalysis(
            WeekQuery(weekStart: DateTime(2026, 12, 21), today: testNow),
          ),
        );
        expect(future.volume.isFuture, isTrue);
        expect(future.volume.isEmpty, isTrue);
        expect(future.balance, isNull);
        expect(future.zones, isNull);
      },
    );

    test('gestión del rendimiento: un punto por día hasta hoy', () async {
      final w = TrainingWorld();
      for (final r in TrendRange.values) {
        final points = ok(
          await w.getPerformanceTrend(TrendQuery(range: r, today: testNow)),
        );
        expect(points, hasLength(r.days));
        expect(points.last.date, DateTime(2026, 12, 10));
      }
    });

    test('guardar métricas a mano las deja en la recuperación', () async {
      final w = TrainingWorld(hasDevice: false);
      expect(ok(await w.trainingRepository.getRecovery()).hasData, isFalse);
      final saved = ok(
        await w.saveRecoveryMetrics(
          const RecoveryEntry(sleepHours: 7.5, restingHr: 52, hrv: 60),
        ),
      );
      expect(saved.metrics.map((m) => m.value), [60, 52, 7.5]);
      expect(saved.metrics.every((m) => m.source == null), isTrue);
      expect(ok(await w.trainingRepository.getRecovery()).hasData, isTrue);

      w.training.failSave = true;
      expect(
        await w.saveRecoveryMetrics(
          const RecoveryEntry(sleepHours: 7, restingHr: 50, hrv: 60),
        ),
        isA<Err<Object>>().having(
          (e) => e.failure,
          'failure',
          const TrainingFailure(TrainingFailureType.saveFailed),
        ),
      );
    });
  });
}
