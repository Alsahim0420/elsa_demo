import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/getting_started.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/health_permission.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/onboarding_progress.dart';
import 'package:app_elsa_360/features/onboarding/domain/usecases/complete_entry.dart';
import 'package:app_elsa_360/features/onboarding/presentation/bloc/device_connect/device_connect_bloc.dart';
import 'package:app_elsa_360/features/onboarding/presentation/bloc/onboarding_flow/onboarding_flow_bloc.dart';
import 'package:app_elsa_360/features/onboarding/presentation/bloc/onboarding_gate/onboarding_gate_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'onboarding_test_helpers.dart';

const _plan = TrainingPlanSummaryModel(
  goalName: 'Mantener la forma',
  daysPerWeek: 4,
  weeklyHours: 6,
  initialFtpWatts: 200,
);

final _fullProfile = BasicProfileModel(
  birthDate: DateTime(1990, 3, 14),
  sex: Sex.female,
  weightKg: 62,
  heightCm: 168,
  level: SportLevel.intermediate,
);

const _garmin = {Integration.garmin: ConnectionStatus.connected};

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

    test('una cuenta con todos los pasos hechos va a Inicio', () async {
      expect(await stageFor('u-terms'), OnboardingStage.done);
    });

    test('una cuenta existente con pasos pendientes los ve al entrar, aunque '
        'ya los hubiera saltado', () async {
      expect(await stageFor('u-laura'), OnboardingStage.entryPending);
    });

    test('sin pasos pendientes (plan, datos y reloj) no se abre', () async {
      await world.remote.save(
        'u-completa',
        OnboardingProgressModel(
          integrations: _garmin,
          basicProfile: _fullProfile,
          plan: _plan,
        ),
      );
      expect(await stageFor('u-completa'), OnboardingStage.done);
    });

    test('falta solo un paso (datos básicos): se abre', () async {
      await world.remote.save(
        'u-sin-datos',
        const OnboardingProgressModel(integrations: _garmin, plan: _plan),
      );
      expect(await stageFor('u-sin-datos'), OnboardingStage.entryPending);
    });

    test('con el plan pero sin reloj, se abre', () async {
      await world.remote.save(
        'u-sin-reloj',
        OnboardingProgressModel(basicProfile: _fullProfile, plan: _plan),
      );
      expect(await stageFor('u-sin-reloj'), OnboardingStage.entryPending);
    });

    test('abierto, completar sus pasos no lo cierra hasta terminar', () async {
      await world.remote.save(
        'u-sin-reloj',
        OnboardingProgressModel(basicProfile: _fullProfile, plan: _plan),
      );
      expect(await stageFor('u-sin-reloj'), OnboardingStage.entryPending);
      final gate = sl<OnboardingGateBloc>();

      final bloc = sl<DeviceConnectBloc>();
      final connected = until(bloc.stream, (s) => s.hasConnected);
      bloc.add(const DeviceToggled(Integration.garmin, connected: true));
      await connected;
      expect(gate.state.stage, OnboardingStage.entryPending);

      final done = until(gate.stream, (s) => s.stage == OnboardingStage.done);
      await sl<CompleteEntry>()(const NoParams());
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

    test('al volver a abrir la app se abre otra vez mientras queden pasos; '
        'con todo hecho, no', () async {
      await stageFor('u-nueva');
      await world.restart();
      expect(await stageFor('u-nueva'), OnboardingStage.entryPending);

      // Saltado en esta apertura: Inicio hasta cerrar la app.
      final gate = sl<OnboardingGateBloc>();
      final done = until(gate.stream, (s) => s.stage == OnboardingStage.done);
      await sl<CompleteEntry>()(const NoParams());
      await done;
      await world.restart();
      expect(await stageFor('u-nueva'), OnboardingStage.entryPending);

      await world.remote.save(
        'u-hecha',
        OnboardingProgressModel(
          integrations: _garmin,
          basicProfile: _fullProfile,
          plan: _plan,
        ),
      );
      expect(await stageFor('u-hecha'), OnboardingStage.done);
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
  });

  group('OnboardingFlowBloc', () {
    test(
      'cuenta nueva: objetivos, datos y dispositivos, en ese orden',
      () async {
        await world.repository.load('u-nueva');
        expect(sl<OnboardingFlowBloc>().state.steps, [
          GettingStartedStep.seasonGoals,
          GettingStartedStep.completeProfile,
          GettingStartedStep.syncDevices,
        ]);
      },
    );

    test('solo se muestran los pasos pendientes', () async {
      await world.remote.save(
        'u-con-plan',
        const OnboardingProgressModel(integrations: _garmin, plan: _plan),
      );
      await world.repository.load('u-con-plan');
      expect(sl<OnboardingFlowBloc>().state.steps, [
        GettingStartedStep.completeProfile,
      ]);
    });

    test('avanza, vuelve y al pasar del último cierra las páginas', () async {
      await stageFor('u-nueva');
      final bloc = sl<OnboardingFlowBloc>();
      expect(bloc.state.isFirst, isTrue);

      var moved = until(bloc.stream, (s) => s.index == 1);
      bloc.add(const OnboardingFlowNextPressed());
      expect((await moved).step, GettingStartedStep.completeProfile);

      moved = until(bloc.stream, (s) => s.index == 0);
      bloc.add(const OnboardingFlowBackPressed());
      await moved;

      moved = until(bloc.stream, (s) => s.index == 2);
      bloc
        ..add(const OnboardingFlowNextPressed())
        ..add(const OnboardingFlowNextPressed());
      expect((await moved).isLast, isTrue);

      final gate = sl<OnboardingGateBloc>();
      final done = until(gate.stream, (s) => s.stage == OnboardingStage.done);
      final finished = until(
        bloc.stream,
        (s) => s.status == OnboardingFlowStatus.finished,
      );
      bloc.add(const OnboardingFlowNextPressed());
      await finished;
      await done;
      expect(world.repository.current!.entryCompleted, isTrue);
    });

    test('si guardar falla al cerrar, sigue abierto con el aviso', () async {
      await world.repository.load('u-nueva');
      final bloc = sl<OnboardingFlowBloc>();
      bloc
        ..add(const OnboardingFlowNextPressed())
        ..add(const OnboardingFlowNextPressed());
      await until(bloc.stream, (s) => s.isLast);

      world.remote.failSaves = true;
      final failed = until(bloc.stream, (s) => s.failure != null);
      bloc.add(const OnboardingFlowNextPressed());
      final s = await failed;
      expect(s.status, OnboardingFlowStatus.active);
      expect(world.repository.current!.entryCompleted, isFalse);
    });
  });
}
