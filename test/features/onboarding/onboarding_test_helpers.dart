import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/fake_health_permission_service.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/fake_onboarding_remote_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:app_elsa_360/features/profile/data/datasources/fake_profile_remote_data_source.dart';

import '../auth/auth_test_helpers.dart';

/// Lo que sobrevive a «cerrar la app»: el servidor simulado y lo guardado en
/// el equipo. [restart] vuelve a crear todo lo demás (repositorio, blocs).
class OnboardingWorld {
  final remote = FakeOnboardingRemoteDataSource(latency: Duration.zero);
  final local = InMemoryOnboardingLocalDataSource();
  final health = FakeHealthPermissionService(available: true);
  final profile = FakeProfileRemoteDataSource(latency: Duration.zero);

  Future<void> restart() => initTestDependencies(
    onboardingRemote: remote,
    onboardingLocal: local,
    healthPermissions: health,
    profileRemote: profile,
  );

  OnboardingRepository get repository => sl<OnboardingRepository>();
}

/// Espera a que [stream] emita un estado que cumpla [test].
Future<S> until<S>(Stream<S> stream, bool Function(S) test) =>
    stream.firstWhere(test).timeout(const Duration(seconds: 2));

/// Como [OnboardingWorld.restart], pero en una plataforma sin Apple Health.
Future<void> initTestDepsWithoutHealth(OnboardingWorld world) =>
    initTestDependencies(
      onboardingRemote: world.remote,
      onboardingLocal: world.local,
      healthPermissions: FakeHealthPermissionService(available: false),
      profileRemote: world.profile,
    );
