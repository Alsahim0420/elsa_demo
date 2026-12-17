import 'dart:async';

import '../../../../core/error/result.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/referral.dart';
import '../../domain/entities/social_provider.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_exception.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/social_auth_data_source.dart';
import '../models/auth_session_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._remote, required this._social});

  final AuthRemoteDataSource _remote;
  final SocialAuthDataSource _social;
  final _controller = StreamController<AuthSession>.broadcast();
  AuthSession _session = const AuthSession.unknown();

  @override
  Stream<AuthSession> get sessionChanges => _controller.stream;

  @override
  AuthSession get currentSession => _session;

  @override
  List<SocialProvider> get availableProviders => _social.availableProviders;

  void _publish(AuthSession session) {
    _session = session;
    _controller.add(session);
  }

  /// Ejecuta una llamada que devuelve sesión, la publica y traduce errores.
  Future<Result<AuthSession>> _session$(
    Future<AuthSessionModel> Function() call,
  ) => _guard(() async {
    final session = (await call()).toEntity();
    _publish(session);
    return session;
  });

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on AuthException catch (e) {
      return Err(_toFailure(e));
    } catch (_) {
      return const Err(AuthFailure(AuthFailureType.unknown));
    }
  }

  static AuthFailure _toFailure(AuthException e) => AuthFailure(
    switch (e.code) {
      AuthException.invalidCredentials => AuthFailureType.invalidCredentials,
      AuthException.expired => AuthFailureType.expired,
      AuthException.network => AuthFailureType.network,
      AuthException.forbidden => AuthFailureType.forbidden,
      AuthException.emailInUse => AuthFailureType.emailInUse,
      AuthException.invalidCode => AuthFailureType.invalidCode,
      AuthException.tooManyRequests => AuthFailureType.tooManyRequests,
      AuthException.cancelled => AuthFailureType.cancelled,
      _ => AuthFailureType.unknown,
    },
    retryAfter: e.retryAfterSeconds == null
        ? null
        : Duration(seconds: e.retryAfterSeconds!),
  );

  @override
  Future<Result<AuthSession>> restoreSession() async {
    final result = await _session$(
      () async =>
          await _social.restoreSession() ?? await _remote.currentSession(),
    );
    // Si no se pudo restaurar, se trata como sin sesión.
    if (result is Err<AuthSession>) {
      _publish(const AuthSession.unauthenticated());
    }
    return result;
  }

  @override
  Future<Result<AuthSession>> signInWithEmail({
    required String email,
    required String password,
  }) => _session$(() => _remote.signInWithEmail(email, password));

  @override
  Future<Result<AuthSession>> signInWithProvider(SocialProvider provider) =>
      _session$(() => _social.signIn(provider));

  @override
  Future<Result<AuthSession>> signUp({
    required String name,
    required String email,
    required String password,
    String? referralCode,
  }) => _session$(
    () => _remote.signUp(
      name: name,
      email: email,
      password: password,
      referralCode: referralCode,
    ),
  );

  @override
  Future<Result<Referral>> lookupReferral(String code) =>
      _guard(() async => (await _remote.lookupReferral(code)).toEntity());

  @override
  Future<Result<String>> myReferralCode() => _guard(_remote.myReferralCode);

  @override
  Future<Result<AuthSession>> verifyEmail({required String code}) =>
      _session$(() => _remote.verifyEmail(code));

  @override
  Future<Result<Duration>> resendVerificationCode() => _guard(
    () async => Duration(seconds: await _remote.resendVerificationCode()),
  );

  @override
  Future<Result<void>> requestPasswordReset({required String email}) =>
      _guard(() => _remote.requestPasswordReset(email));

  @override
  Future<Result<void>> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) => _guard(
    () => _remote.confirmPasswordReset(
      email: email,
      code: code,
      newPassword: newPassword,
    ),
  );

  @override
  Future<Result<AuthSession>> acceptTerms() => _session$(_remote.acceptTerms);

  @override
  Future<Result<AuthSession>> reactivateAccount() =>
      _session$(_remote.reactivateAccount);

  @override
  Future<Result<void>> signOut() => _guard(() async {
    await _social.signOut();
    await _remote.signOut();
    _publish(const AuthSession.unauthenticated());
  });

  static const _noUser = AuthException(AuthException.forbidden);

  @override
  Future<Result<AuthSession>> deactivateAccount() => _session$(() async {
    final user = _session.user;
    if (user == null) throw _noUser;
    final session = await _remote.deactivateAccount(
      user.id,
      user.email,
      user.name,
    );
    await _social.signOut();
    return session;
  });

  @override
  Future<Result<void>> deleteAccount() => _guard(() async {
    final user = _session.user;
    if (user == null) throw _noUser;
    await _remote.deleteAccount(user.id);
    await _social.signOut();
    _publish(const AuthSession.unauthenticated());
  });

  /// Para liberar el stream (tests).
  Future<void> dispose() => _controller.close();
}
