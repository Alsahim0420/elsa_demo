import 'auth_exception.dart';
import 'auth_remote_data_source.dart';
import '../models/auth_session_model.dart';
import '../models/referral_model.dart';

/// API simulada: responde con el mismo JSON que dará el backend y permite
/// forzar cada estado del diseño con datos de prueba.
///
/// Cuenta de prueba: `laura.gomez@ejemplo.co` · `elsa1234`.
///
/// Correos que fuerzan un estado al entrar (cualquier contraseña):
/// - `vencido@ejemplo.co` → «Tu intento de entrar venció».
/// - `sinconexion@ejemplo.co` → «Algo salió mal» con Reintentar.
/// - `sinpermiso@ejemplo.co` → «No tienes acceso a esta sección».
/// - `desactivada@ejemplo.co` → Cuenta desactivada.
/// - `terminos@ejemplo.co` → Hoja de términos sobre Entrar. El primer
///   intento de aceptar falla («Error al guardar»); «Reintentar» funciona.
///
/// Registro: `existe@ejemplo.co` ya está en uso. Código de verificación y de
/// recuperación: `123456`. Código de referido: `LAURA7Q`.
class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  FakeAuthRemoteDataSource({
    this.latency = const Duration(milliseconds: 900),
    this.resendCooldown = const Duration(seconds: 120),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration latency;

  /// Espera entre reenvíos del código de verificación (pendiente de decisión
  /// de producto en Penpot: «Reenvío en espera», 120 s).
  final Duration resendCooldown;
  final DateTime Function() _clock;

  static const validCode = '123456';
  static const deactivatedUntil = '2027-01-06T00:00:00.000';

  final Map<String, Map<String, String>> _users = {
    'laura.gomez@ejemplo.co': {
      'id': 'u-laura',
      'name': 'Laura Gómez',
      'password': 'elsa1234',
    },
    'existe@ejemplo.co': {
      'id': 'u-existe',
      'name': 'Carlos Rueda',
      'password': 'elsa1234',
    },
  };

  Map<String, dynamic> _session = {'status': 'unauthenticated'};
  DateTime? _nextResendAt;
  bool _termsSaveFailed = false;

  Future<void> _delay() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  AuthSessionModel _set(Map<String, dynamic> json) {
    _session = json;
    return AuthSessionModel.fromJson(json);
  }

  Map<String, dynamic> _userJson(String email) {
    final u = _users[email]!;
    return {'id': u['id'], 'email': email, 'name': u['name']};
  }

  @override
  Future<AuthSessionModel> currentSession() async {
    await _delay();
    return AuthSessionModel.fromJson(_session);
  }

  @override
  Future<AuthSessionModel> resolveSession(
    AuthSessionModel fromProvider,
  ) async => _set(fromProvider.toJson());

  @override
  Future<AuthSessionModel> signInWithEmail(
    String email,
    String password,
  ) async {
    await _delay();
    final e = email.toLowerCase();
    switch (e) {
      case 'vencido@ejemplo.co':
        throw const AuthException(AuthException.expired);
      case 'sinconexion@ejemplo.co':
        throw const AuthException(AuthException.network);
      case 'sinpermiso@ejemplo.co':
        throw const AuthException(AuthException.forbidden);
      case 'desactivada@ejemplo.co':
        return _set({
          'status': 'deactivated',
          'user': {'id': 'u-off', 'email': e, 'name': 'Andrés Pardo'},
          'reactivable_until': deactivatedUntil,
        });
      case 'terminos@ejemplo.co':
        return _set({
          'status': 'terms_pending',
          'user': {'id': 'u-terms', 'email': e, 'name': 'Sofía Ríos'},
        });
    }
    final user = _users[e];
    if (user == null || user['password'] != password) {
      throw const AuthException(AuthException.invalidCredentials);
    }
    return _set({'status': 'authenticated', 'user': _userJson(e)});
  }

  @override
  Future<AuthSessionModel> signUp({
    required String name,
    required String email,
    required String password,
    String? referralCode,
  }) async {
    await _delay();
    final e = email.toLowerCase();
    if (_users.containsKey(e)) {
      throw const AuthException(AuthException.emailInUse);
    }
    _users[e] = {
      'id': 'u-${_users.length + 1}',
      'name': name,
      'password': password,
    };
    _nextResendAt = null;
    return _set({
      'status': 'pending_verification',
      'user': _userJson(e),
      'pending_email': e,
    });
  }

  @override
  Future<ReferralModel> lookupReferral(String code) async {
    await _delay();
    if (code != 'LAURA7Q') {
      throw const AuthException(AuthException.invalidCode);
    }
    return ReferralModel.fromJson({
      'code': code,
      'inviter_name': 'Laura Martínez',
    });
  }

  /// En el simulador todas las cuentas comparten `LAURA7Q`.
  @override
  Future<String> myReferralCode() async {
    await _delay();
    return 'LAURA7Q';
  }

  @override
  Future<AuthSessionModel> verifyEmail(String email, String code) async {
    await _delay();
    if (code != validCode) {
      throw const AuthException(AuthException.invalidCode);
    }
    return _set({'status': 'authenticated', 'user': _session['user']});
  }

  @override
  Future<int> resendVerificationCode(String email) async {
    await _delay();
    final now = _clock();
    final next = _nextResendAt;
    if (next != null && now.isBefore(next)) {
      throw AuthException(
        AuthException.tooManyRequests,
        retryAfterSeconds: next.difference(now).inSeconds,
      );
    }
    _nextResendAt = now.add(resendCooldown);
    return resendCooldown.inSeconds;
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    await _delay();
    if (email.toLowerCase() == 'sinconexion@ejemplo.co') {
      throw const AuthException(AuthException.network);
    }
    // Por privacidad no se revela si el correo existe.
  }

  @override
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _delay();
    if (code != validCode) {
      throw const AuthException(AuthException.invalidCode);
    }
    final user = _users[email.toLowerCase()];
    if (user != null) user['password'] = newPassword;
  }

  @override
  Future<AuthSessionModel> acceptTerms() async {
    await _delay();
    final user = _session['user'] as Map<String, dynamic>?;
    if (user?['id'] == 'u-terms' && !_termsSaveFailed) {
      _termsSaveFailed = true;
      throw const AuthException(AuthException.network);
    }
    return _set({'status': 'authenticated', 'user': _session['user']});
  }

  @override
  Future<AuthSessionModel> reactivateAccount() async {
    await _delay();
    return _set({'status': 'authenticated', 'user': _session['user']});
  }

  @override
  Future<void> signOut() async {
    await _delay();
    _session = {'status': 'unauthenticated'};
  }

  /// Plazo para reactivar una cuenta que se acaba de desactivar.
  static const reactivationWindow = Duration(days: 30);

  @override
  Future<AuthSessionModel> deactivateAccount(
    String userId,
    String email,
    String name,
  ) async {
    await _delay();
    final until = _clock().add(reactivationWindow);
    return _set({
      'status': 'deactivated',
      'user': {'id': userId, 'email': email, 'name': name},
      'reactivable_until': DateTime(
        until.year,
        until.month,
        until.day,
      ).toIso8601String(),
    });
  }

  /// Cuentas eliminadas (ya no pueden entrar con correo).
  final Set<String> deleted = {};

  @override
  Future<void> deleteAccount(String userId) async {
    await _delay();
    deleted.add(userId);
    _users.removeWhere((_, u) => u['id'] == userId);
    _session = {'status': 'unauthenticated'};
  }
}
