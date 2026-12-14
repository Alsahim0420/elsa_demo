import '../../../goals/domain/entities/goal.dart';
import 'integration_provider.dart';

/// Actividad que trae un proveedor al sincronizar. No tiene pantalla en
/// esta versión: completa sesiones del plan y suma a los retos.
class SyncedActivity {
  const SyncedActivity({
    required this.id,
    required this.provider,
    required this.sport,
    required this.startedAt,
    required this.minutes,
    this.distanceKm,
    this.elevationM,
    this.indoor = false,
  });

  final String id;
  final IntegrationProvider provider;
  final GoalSport sport;
  final DateTime startedAt;
  final int minutes;
  final double? distanceKm;
  final int? elevationM;

  /// Rodillo o banda.
  final bool indoor;
}

/// Resultado de sincronizar: lo importado y las sesiones del plan que
/// quedaron hechas.
class SyncResult {
  const SyncResult({
    required this.provider,
    required this.activities,
    this.completedSessionIds = const [],
  });

  final IntegrationProvider provider;
  final List<SyncedActivity> activities;
  final List<String> completedSessionIds;
}
