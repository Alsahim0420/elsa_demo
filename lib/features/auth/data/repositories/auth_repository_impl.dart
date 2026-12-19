import 'dart:async';

import '../../../../core/error/result.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/referral.dart';
import '../../domain/entities/social_provider.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_exception.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/social_auth_data_source.dart';
import '../models/auth_session_model.dart';

/// Offline first: cada sesión que llega del servidor se guarda en el
/// teléfono ([AuthLocalDataSource]). Al abrir la app se publica primero la
/// guardada (se entra sin esperar a la red) y luego la del servidor; sin
/// conexión se sigue con la guardada.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remote,
    required this._social,
    required this._local,
  });

  final AuthRemoteDataSource _remote;
  final SocialAuthDataSource _social;
  final AuthLocalDataSource _local;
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
    final model = await call();
    await _save(model);
    final session = model.toEntity();
    _publish(session);
    return session;
  });

  /// La caché es la mejor intención: si el teléfono no puede guardar, la
  /// sesión sigue en memoria.
  Future<void> _save(AuthSessionModel model) async {
    try {
      if (model.status == AuthStatusModel.unauthenticated) {
        await _local.clear();
      } else {
        await _local.writeSession(model);
      }
    } catch (_) {}
  }

  Future<AuthSessionModel?> _cached() async {
    try {
      return await _local.readSession();
    } catch (_) {
      return null;
    }
  }

  Future<void> _forget() async {
    try {
      await _local.clear();
    } catch (_) {}
  }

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
      AuthException.linkRequired => AuthFailureType.linkRequired,
      AuthException.passwordResetRequired =>
        AuthFailureType.passwordResetRequired,
      _ => AuthFailureType.unknown,
    },
    retryAfter: e.retryAfterSeconds == null
        ? null
        : Duration(seconds: e.retryAfterSeconds!),
  );

  @override
  Future<Result<AuthSession>> restoreSession() async {
    final cached = await _cached();
    // 1. Lo guardado, al instante (también sin conexión).
    if (cached != null) _publish(cached.toEntity());

    // 2. Lo que diga el servidor.
    final result = await _session$(() async {
      final provider = await _social.restoreSession();
      final remote = provider != null
          ? await _remote.resolveSession(provider)
          : await _remote.currentSession();
      // El código del registro pendiente solo lo recuerda el teléfono.
      if (remote.status == AuthStatusModel.unauthenticated &&
          cached?.status == AuthStatusModel.pendingVerification) {
        return cached!;
      }
      return remote;
    });

    if (result is Err<AuthSession>) {
      final failure = result.failure;
      final offline =
          failure is AuthFailure && failure.type == AuthFailureType.network;
      // Sin conexión se sigue con la sesión guardada.
      if (offline && cached != null) return Ok(cached.toEntity());
      // Si no se pudo restaurar, se trata como sin sesión.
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
      _session$(
        () async => _remote.resolveSession(await _social.signIn(provider)),
      );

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
      _session$(() => _remote.verifyEmail(_pendingEmail, code));

  /// Correo al que se mandó el código del registro.
  String get _pendingEmail =>
      _session.pendingEmail ?? _session.user?.email ?? '';

  @override
  Future<Result<Duration>> resendVerificationCode() => _guard(
    () async =>
        Duration(seconds: await _remote.resendVerificationCode(_pendingEmail)),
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
    // Primero el servidor (aún con el token) y luego el proveedor.
    await _remote.signOut();
    await _social.signOut();
    await _forget();
    _publish(const AuthSession.unauthenticated());
  });

  static const _noUser = AuthException(AuthException.forbidden);

  @override
  Future<Result<AuthSession>> deactivateAccount() => _session$(() async {
    final user = _session.user;
    if (user == null) throw _noUser;
    // Los tokens se conservan: reactivar es una llamada con sesión.
    return _remote.deactivateAccount(user.id, user.email, user.name);
  });

  @override
  Future<Result<void>> deleteAccount() => _guard(() async {
    final user = _session.user;
    if (user == null) throw _noUser;
    await _remote.deleteAccount(user.id);
    await _social.signOut();
    await _forget();
    _publish(const AuthSession.unauthenticated());
  });

  /// Para liberar el stream (tests).
  Future<void> dispose() => _controller.close();
}
