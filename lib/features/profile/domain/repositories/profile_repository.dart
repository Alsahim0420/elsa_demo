import '../../../../core/error/result.dart';
import '../entities/profile.dart';
import '../entities/profile_summary.dart';

/// Perfil de la persona con sesión: fuente única de sus datos.
///
/// Cada cambio se publica en [profileChanges] para que onboarding, plan,
/// Entreno, Inicio y seguimiento se actualicen sin recargar.
abstract interface class ProfileRepository {
  Stream<Profile> get profileChanges;

  /// `null` sin perfil cargado.
  Profile? get current;

  /// Carga el perfil de [userId]. Si la cuenta es nueva lo crea con [name].
  Future<Result<Profile>> load(String userId, {String name = ''});

  /// Olvida el perfil en memoria (al salir).
  void clear();

  /// El perfil cargado (o lo vuelve a pedir si falló antes).
  Future<Result<Profile>> getProfile();

  Future<Result<ProfileSummary>> getSummary(
    StatsPeriod period,
    StatsSport sport,
  );

  /// Guarda el perfil completo. Si falla, no cambia.
  Future<Result<Profile>> save(Profile profile);

  /// Elige y sube una foto nueva; devuelve su dirección.
  Future<Result<String>> changePhoto();
}
