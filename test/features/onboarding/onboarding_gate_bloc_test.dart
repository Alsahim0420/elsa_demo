import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/health_permission.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/onboarding_progress.dart';
import 'package:app_elsa_360/features/onboarding/domain/usecases/complete_entry.dart';
import 'package:app_elsa_360/features/onboarding/presentation/bloc/device_connect/device_connect_bloc.dart';
import 'package:app_elsa_360/features/onboarding/presentation/bloc/onboarding_gate/onboarding_gate_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'onboarding_test_helpers.dart';

void main() {
  late OnboardingWorld world;

  setUp(() async {
    world = OnboardingWorld();
    await world.restart();
  });

  Future<OnboardingStage> stageFor(String? userId) async {
    final gate = sl<OnboardingGateBloc>();
    final loaded = until(
      gate.stream,
      (s) => s.userId == userId && s.stage != OnboardingStage.unknown,
    );
    gate.add(OnboardingUserChanged(userId));
    return (await loaded).stage;
  }

  group('OnboardingGateBloc', () {
    test('una cuenta nueva empieza con la entrada pendiente', () async {
      expect(sl<OnboardingGateBloc>().state.stage, OnboardingStage.unknown);
      expect(await stageFor('u-nueva'), OnboardingStage.entryPending);
    });

    test('una cuenta que ya hizo la entrada va a Inicio', () async {
      expect(await stageFor('u-laura'), OnboardingStage.done);
    });

    test(
      'sin pasos pendientes (plan y reloj) no se abre el onboarding',
      () async {
        await world.remote.save(
          'u-completa',
          const OnboardingProgressModel(
            integrations: {Integration.garmin: ConnectionStatus.connected},
            plan: TrainingPlanSummaryModel(
              goalName: 'Mantener la forma',
              daysPerWeek: 4,
              weeklyHours: 6,
              initialFtpWatts: 200,
            ),
          ),
        );
        expect(await stageFor('u-completa'), OnboardingStage.done);
      },
    );

    test('con el plan pero sin reloj, el onboarding se abre', () async {
      await world.remote.save(
        'u-sin-reloj',
        const OnboardingProgressModel(
          plan: TrainingPlanSummaryModel(
            goalName: 'Mantener la forma',
            daysPerWeek: 4,
            weeklyHours: 6,
            initialFtpWatts: 200,
          ),
        ),
      );
      expect(await stageFor('u-sin-reloj'), OnboardingStage.entryPending);
    });

    test('abierto, completar sus pasos no lo cierra hasta terminar', () async {
      await world.remote.save(
        'u-sin-reloj',
        const OnboardingProgressModel(
          plan: TrainingPlanSummaryModel(
            goalName: 'Mantener la forma',
            daysPerWeek: 4,
            weeklyHours: 6,
            initialFtpWatts: 200,
          ),
        ),
      );
      expect(await stageFor('u-sin-reloj'), OnboardingStage.entryPending);
      final gate = sl<OnboardingGateBloc>();

      final bloc = sl<DeviceConnectBloc>();
      final connected = until(bloc.stream, (s) => s.hasConnected);
      bloc.add(const DeviceToggled(Integration.garmin, connected: true));
      await connected;
      expect(gate.state.stage, OnboardingStage.entryPending);

      final done = until(gate.stream, (s) => s.stage == OnboardingStage.done);
      bloc.add(const DeviceEntryFinished());
      expect((await done).stage, OnboardingStage.done);
    });

    test('terminar la entrada la marca hecha', () async {
      await stageFor('u-nueva');
      final gate = sl<OnboardingGateBloc>();
      final done = until(gate.stream, (s) => s.stage == OnboardingStage.done);
      await sl<CompleteEntry>()(const NoParams());
      expect((await done).stage, OnboardingStage.done);
    });

    test('al salir se olvida el progreso', () async {
      await stageFor('u-nueva');
      final gate = sl<OnboardingGateBloc>();
      final cleared = until(gate.stream, (s) => s.userId == null);
      gate.add(const OnboardingUserChanged(null));
      expect((await cleared).stage, OnboardingStage.unknown);
      expect(world.repository.current, isNull);
    });

    test('retoma tras cerrar la app: pendiente sigue pendiente', () async {
      await stageFor('u-nueva');
      await world.restart();
      expect(await stageFor('u-nueva'), OnboardingStage.entryPending);

      await sl<CompleteEntry>()(const NoParams());
      await world.restart();
      expect(await stageFor('u-nueva'), OnboardingStage.done);
    });
  });

  group('DeviceConnectBloc', () {
    setUp(() => world.repository.load('u-nueva'));

    test('conectar muestra «Continuar»', () async {
      final bloc = sl<DeviceConnectBloc>();
      expect(bloc.state.hasConnected, isFalse);
      final connected = until(bloc.stream, (s) => s.hasConnected);
      bloc.add(const DeviceToggled(Integration.garmin, connected: true));
      await connected;
      expect(
        world.repository.current!.statusOf(Integration.garmin),
        ConnectionStatus.connected,
      );
    });

    test('negar Apple Health deja el aviso y abre Ajustes', () async {
      world.health.result = HealthPermissionStatus.denied;
      final bloc = sl<DeviceConnectBloc>();
      final denied = until(bloc.stream, (s) => s.healthDenied);
      bloc.add(const DeviceToggled(Integration.appleHealth, connected: true));
      final s = await denied;
      expect(s.hasConnected, isFalse);
      expect(s.failure, isNull);

      bloc.add(const DevicePermissionSettingsRequested());
      await Future<void>.delayed(Duration.zero);
      expect(world.health.settingsOpened, 1);
    });

    test('sin Apple Health en la plataforma no se ofrece', () async {
      await initTestDepsWithoutHealth(world);
      await world.repository.load('u-nueva');
      expect(
        sl<DeviceConnectBloc>().state.available,
        isNot(contains(Integration.appleHealth)),
      );
    });

    test('si guardar falla, la entrada sigue pendiente', () async {
      world.remote.failSaves = true;
      final bloc = sl<DeviceConnectBloc>();
      final failed = until(
        bloc.stream,
        (s) => s.status == DeviceConnectStatus.failure,
      );
      bloc.add(const DeviceEntryFinished());
      await failed;
      expect(world.repository.current!.entryCompleted, isFalse);
    });
  });
}
