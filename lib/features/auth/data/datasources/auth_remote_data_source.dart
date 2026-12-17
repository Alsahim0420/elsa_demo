import '../models/auth_session_model.dart';
import '../models/referral_model.dart';

/// API de acceso con correo (Google y Apple van por `SocialAuthDataSource`).
/// Lanza `AuthException` cuando algo falla.
abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> currentSession();

  Future<AuthSessionModel> signInWithEmail(String email, String password);

  Future<AuthSessionModel> signUp({
    required String name,
    required String email,
    required String password,
    String? referralCode,
  });

  Future<ReferralModel> lookupReferral(String code);

  /// Mi código para invitar (el mismo que otros escriben al registrarse).
  Future<String> myReferralCode();

  Future<AuthSessionModel> verifyEmail(String code);

  /// Devuelve los segundos que hay que esperar para el siguiente reenvío.
  Future<int> resendVerificationCode();

  Future<void> requestPasswordReset(String email);

  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<AuthSessionModel> acceptTerms();

  Future<AuthSessionModel> reactivateAccount();

  Future<void> signOut();

  /// Desactiva la cuenta de [userId]: queda desactivada y se puede
  /// reactivar hasta la fecha que devuelve la sesión.
  Future<AuthSessionModel> deactivateAccount(
    String userId,
    String email,
    String name,
  );

  /// Elimina la cuenta de [userId] y cierra la sesión.
  Future<void> deleteAccount(String userId);
}
