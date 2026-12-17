import '../../../../core/error/result.dart';
import '../entities/auth_session.dart';
import '../entities/referral.dart';
import '../entities/social_provider.dart';

/// Contrato del acceso. La capa de datos lo implementa; presentación solo lo
/// usa a través de los casos de uso.
///
/// Las operaciones que cambian la sesión la publican también en
/// [sessionChanges], que es lo que escucha el `AuthBloc` para redirigir.
abstract interface class AuthRepository {
  /// Sesión actual y sus cambios.
  Stream<AuthSession> get sessionChanges;

  /// Último valor conocido de la sesión.
  AuthSession get currentSession;

  /// Restaura la sesión guardada al arrancar.
  Future<Result<AuthSession>> restoreSession();

  /// Proveedores disponibles en esta plataforma (Apple puede no estarlo).
  List<SocialProvider> get availableProviders;

  Future<Result<AuthSession>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Result<AuthSession>> signInWithProvider(SocialProvider provider);

  Future<Result<AuthSession>> signUp({
    required String name,
    required String email,
    required String password,
    String? referralCode,
  });

  /// Datos de quien invitó, a partir de un código de referido.
  Future<Result<Referral>> lookupReferral(String code);

  /// Mi código de referido.
  Future<Result<String>> myReferralCode();

  Future<Result<AuthSession>> verifyEmail({required String code});

  /// Reenvía el código de verificación. Devuelve cuánto hay que esperar para
  /// el siguiente reenvío.
  Future<Result<Duration>> resendVerificationCode();

  Future<Result<void>> requestPasswordReset({required String email});

  Future<Result<void>> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<Result<AuthSession>> acceptTerms();

  Future<Result<AuthSession>> reactivateAccount();

  Future<Result<void>> signOut();

  /// Desactiva la cuenta: la sesión pasa a `deactivated` (se puede
  /// reactivar hasta `reactivableUntil`).
  Future<Result<AuthSession>> deactivateAccount();

  /// Elimina la cuenta: la sesión pasa a `unauthenticated`.
  Future<Result<void>> deleteAccount();
}
