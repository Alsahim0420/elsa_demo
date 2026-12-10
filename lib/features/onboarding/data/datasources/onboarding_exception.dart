/// Error de las fuentes de datos del onboarding. El repositorio lo traduce
/// a `OnboardingFailure`.
class OnboardingException implements Exception {
  const OnboardingException(this.code);

  final String code;

  static const saveFailed = 'save_failed';
  static const connectFailed = 'connect_failed';
  static const network = 'network';

  @override
  String toString() => 'OnboardingException($code)';
}
