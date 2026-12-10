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

/// Localizador de servicios de la app.
final sl = GetIt.instance;

/// Registra las dependencias según [config] (por defecto, el ambiente de
/// compilación). En tests se pasan fuentes de datos propias.
///
/// - Google y Apple: Cognito en `qa` y `prod`; simulados en `local`.
/// - Correo, registro, verificación y recuperación: simulados por ahora.
Future<void> initDependencies({
  AppConfig? config,
  AuthRemoteDataSource? authRemote,
  SocialAuthDataSource? socialAuth,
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
}
