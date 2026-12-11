import '../../domain/entities/profile_summary.dart';
import '../models/profile_model.dart';
import '../models/profile_summary_model.dart';

/// API del perfil.
abstract interface class ProfileRemoteDataSource {
  /// `null` si la cuenta aún no tiene perfil.
  Future<ProfileModel?> fetch(String userId);

  /// Crea el perfil de una cuenta nueva (con zonas estimadas por defecto).
  Future<ProfileModel> create(String userId, {required String name});

  Future<ProfileModel> save(ProfileModel profile);

  Future<ProfileSummaryModel> fetchSummary(
    String userId,
    StatsPeriod period,
    StatsSport sport,
  );
}
