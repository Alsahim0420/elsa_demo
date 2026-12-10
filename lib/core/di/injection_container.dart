import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/cognito/cognito_auth_client.dart';
import '../../features/auth/data/datasources/cognito/cognito_social_auth_data_source.dart';
import '../../features/auth/data/datasources/cognito/cognito_token_storage.dart';
import '../../features/auth/data/datasources/fake_auth_remote_data_source.dart';
import '../../features/auth/data/datasources/fake_social_auth_data_source.dart';
import '../../features/auth/data/datasources/social_auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/accept_terms.dart';
import '../../features/auth/domain/usecases/confirm_password_reset.dart';
import '../../features/auth/domain/usecases/get_available_providers.dart';
import '../../features/auth/domain/usecases/lookup_referral.dart';
import '../../features/auth/domain/usecases/reactivate_account.dart';
import '../../features/auth/domain/usecases/request_password_reset.dart';
import '../../features/auth/domain/usecases/resend_verification_code.dart';
import '../../features/auth/domain/usecases/restore_session.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_provider.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/sign_up.dart';
import '../../features/auth/domain/usecases/verify_email.dart';
import '../../features/auth/domain/usecases/watch_session.dart';
import '../../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../../features/auth/presentation/bloc/login/login_bloc.dart';
import '../../features/auth/presentation/bloc/password_reset/password_reset_bloc.dart';
import '../../features/auth/presentation/bloc/register/register_bloc.dart';
import '../../features/auth/presentation/bloc/terms/terms_bloc.dart';
import '../../features/auth/presentation/bloc/verify_account/verify_account_bloc.dart';
import '../../features/onboarding/data/datasources/fake_health_permission_service.dart';
import '../../features/onboarding/data/datasources/fake_onboarding_remote_data_source.dart';
import '../../features/onboarding/data/datasources/onboarding_local_data_source.dart';
import '../../features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/domain/services/health_permission_service.dart';
import '../../features/onboarding/domain/usecases/clear_onboarding.dart';
import '../../features/onboarding/domain/usecases/complete_entry.dart';
import '../../features/onboarding/domain/usecases/create_training_plan.dart';
import '../../features/onboarding/domain/usecases/get_available_integrations.dart';
import '../../features/onboarding/domain/usecases/list_training_goals.dart';
import '../../features/onboarding/domain/usecases/load_onboarding.dart';
import '../../features/onboarding/domain/usecases/open_permission_settings.dart';
import '../../features/onboarding/domain/usecases/save_basic_profile.dart';
import '../../features/onboarding/domain/usecases/save_training_draft.dart';
import '../../features/onboarding/domain/usecases/set_integration.dart';
import '../../features/onboarding/domain/usecases/update_getting_started.dart';
import '../../features/onboarding/domain/usecases/watch_onboarding.dart';
import '../../features/onboarding/presentation/bloc/basic_data/basic_data_bloc.dart';
import '../../features/onboarding/presentation/bloc/device_connect/device_connect_bloc.dart';
import '../../features/onboarding/presentation/bloc/getting_started/getting_started_bloc.dart';
import '../../features/onboarding/presentation/bloc/onboarding_flow/onboarding_flow_bloc.dart';
import '../../features/onboarding/presentation/bloc/onboarding_gate/onboarding_gate_bloc.dart';
import '../../features/onboarding/presentation/bloc/training_wizard/training_wizard_bloc.dart';

/// Localizador de servicios de la app.
final sl = GetIt.instance;

/// Registra las dependencias según [config] (por defecto, el ambiente de
/// compilación). En tests se pasan fuentes de datos propias.
///
/// - Google y Apple: Cognito en `qa` y `prod`; simulados en `local`.
/// - Correo, registro, verificación y recuperación: simulados por ahora.
/// - Onboarding: servidor y permiso de Apple Health simulados; el progreso
///   se guarda en el equipo con `flutter_secure_storage`.
Future<void> initDependencies({
  AppConfig? config,
  AuthRemoteDataSource? authRemote,
  SocialAuthDataSource? socialAuth,
  OnboardingRemoteDataSource? onboardingRemote,
  OnboardingLocalDataSource? onboardingLocal,
  HealthPermissionService? healthPermissions,
}) async {
  await sl.reset();
  final appConfig = config ?? AppConfig.fromEnvironment();

  sl
    ..registerSingleton<AppConfig>(appConfig)
    ..registerLazySingleton<http.Client>(
      http.Client.new,
      dispose: (c) => c.close(),
    );

  // ── Auth · datos ──────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => authRemote ?? FakeAuthRemoteDataSource(),
    )
    ..registerLazySingleton<SocialAuthDataSource>(
      () =>
          socialAuth ??
          (appConfig.usesCognito
              ? CognitoSocialAuthDataSource(
                  config: appConfig.cognito,
                  client: CognitoAuthClient(
                    config: appConfig.cognito,
                    client: sl(),
                  ),
                  storage: SecureCognitoTokenStorage(),
                )
              : const FakeSocialAuthDataSource()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), social: sl()),
    )
    // ── Auth · dominio ──────────────────────────────────────────────────
    ..registerLazySingleton(() => RestoreSession(sl()))
    ..registerLazySingleton(() => WatchSession(sl()))
    ..registerLazySingleton(() => SignInWithEmail(sl()))
    ..registerLazySingleton(() => SignInWithProvider(sl()))
    ..registerLazySingleton(() => GetAvailableProviders(sl()))
    ..registerLazySingleton(() => SignUp(sl()))
    ..registerLazySingleton(() => LookupReferral(sl()))
    ..registerLazySingleton(() => VerifyEmail(sl()))
    ..registerLazySingleton(() => ResendVerificationCode(sl()))
    ..registerLazySingleton(() => RequestPasswordReset(sl()))
    ..registerLazySingleton(() => ConfirmPasswordReset(sl()))
    ..registerLazySingleton(() => AcceptTerms(sl()))
    ..registerLazySingleton(() => ReactivateAccount(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    // ── Auth · presentación ─────────────────────────────────────────────
    // La sesión es global; los formularios, uno nuevo por pantalla.
    ..registerLazySingleton(
      () => AuthBloc(
        restoreSession: sl(),
        watchSession: sl(),
        signOut: sl(),
        reactivateAccount: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory(
      () => LoginBloc(
        signInWithEmail: sl(),
        signInWithProvider: sl(),
        getAvailableProviders: sl(),
      ),
    )
    ..registerFactory(
      () => RegisterBloc(
        signUp: sl(),
        signInWithProvider: sl(),
        lookupReferral: sl(),
        getAvailableProviders: sl(),
      ),
    )
    ..registerFactory(
      () => VerifyAccountBloc(verifyEmail: sl(), resendVerificationCode: sl()),
    )
    ..registerFactory(
      () => PasswordResetBloc(
        requestPasswordReset: sl(),
        confirmPasswordReset: sl(),
      ),
    )
    ..registerFactory(() => TermsBloc(acceptTerms: sl()));

  // ── Onboarding · datos ────────────────────────────────────────────────
  sl
    ..registerLazySingleton<OnboardingRemoteDataSource>(
      () => onboardingRemote ?? FakeOnboardingRemoteDataSource(),
    )
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => onboardingLocal ?? SecureOnboardingLocalDataSource(),
    )
    ..registerLazySingleton<HealthPermissionService>(
      () => healthPermissions ?? FakeHealthPermissionService(),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(remote: sl(), local: sl(), health: sl()),
    )
    // ── Onboarding · dominio ────────────────────────────────────────────
    ..registerLazySingleton(() => LoadOnboarding(sl()))
    ..registerLazySingleton(() => WatchOnboarding(sl()))
    ..registerLazySingleton(() => ClearOnboarding(sl()))
    ..registerLazySingleton(() => CompleteEntry(sl()))
    ..registerLazySingleton(() => GetAvailableIntegrations(sl()))
    ..registerLazySingleton(() => SetIntegration(sl()))
    ..registerLazySingleton(() => OpenPermissionSettings(sl()))
    ..registerLazySingleton(() => SaveBasicProfile(sl()))
    ..registerLazySingleton(() => ListTrainingGoals(sl()))
    ..registerLazySingleton(() => SaveTrainingDraft(sl()))
    ..registerLazySingleton(() => CreateTrainingPlan(sl()))
    ..registerLazySingleton(() => UpdateGettingStarted(sl()))
    // ── Onboarding · presentación ───────────────────────────────────────
    // La puerta es global (decide la redirección); el resto, por pantalla.
    ..registerLazySingleton(
      () => OnboardingGateBloc(
        loadOnboarding: sl(),
        clearOnboarding: sl(),
        watchOnboarding: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory(
      () => OnboardingFlowBloc(completeEntry: sl(), watchOnboarding: sl()),
    )
    ..registerFactory(
      () => DeviceConnectBloc(
        setIntegration: sl(),
        openPermissionSettings: sl(),
        getAvailableIntegrations: sl(),
        watchOnboarding: sl(),
      ),
    )
    ..registerFactory(
      () =>
          GettingStartedBloc(updateGettingStarted: sl(), watchOnboarding: sl()),
    )
    ..registerFactory(
      () => BasicDataBloc(saveBasicProfile: sl(), watchOnboarding: sl()),
    )
    ..registerFactory(
      () => TrainingWizardBloc(
        listTrainingGoals: sl(),
        saveTrainingDraft: sl(),
        saveBasicProfile: sl(),
        createTrainingPlan: sl(),
        watchOnboarding: sl(),
      ),
    );
}
