import '../models/auth_session_model.dart';
import '../models/referral_model.dart';
import '../models/social_credential_model.dart';

/// API de acceso. Lanza `AuthException` cuando algo falla.
abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> currentSession();

  Future<AuthSessionModel> signInWithEmail(String email, String password);

  Future<AuthSessionModel> signInWithSocial(SocialCredentialModel credential);

  Future<AuthSessionModel> signUp({
    required String name,
    required String email,
    required String password,
    String? referralCode,
  });

  Future<ReferralModel> lookupReferral(String code);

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
}
