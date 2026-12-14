import 'package:json_annotation/json_annotation.dart';

import '../../../goals/domain/entities/goal.dart';
import '../../domain/entities/integration_connection.dart';
import '../../domain/entities/integration_provider.dart';
import '../../domain/entities/synced_activity.dart';

part 'integration_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class IntegrationConnectionModel {
  const IntegrationConnectionModel({
    required this.provider,
    this.status = IntegrationStatus.disconnected,
    this.lastSyncAt,
  });

  factory IntegrationConnectionModel.fromJson(Map<String, dynamic> json) =>
      _$IntegrationConnectionModelFromJson(json);

  final IntegrationProvider provider;
  final IntegrationStatus status;
  final DateTime? lastSyncAt;

  Map<String, dynamic> toJson() => _$IntegrationConnectionModelToJson(this);

  IntegrationConnectionModel copyWith({
    IntegrationStatus? status,
    DateTime? Function()? lastSyncAt,
  }) => IntegrationConnectionModel(
    provider: provider,
    status: status ?? this.status,
    lastSyncAt: lastSyncAt != null ? lastSyncAt() : this.lastSyncAt,
  );

  IntegrationConnection toEntity() => IntegrationConnection(
    provider: provider,
    status: status,
    lastSyncAt: lastSyncAt,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class SyncedActivityModel {
  const SyncedActivityModel({
    required this.id,
    required this.provider,
    required this.sport,
    required this.startedAt,
    required this.minutes,
    this.distanceKm,
    this.elevationM,
    this.indoor = false,
  });

  factory SyncedActivityModel.fromJson(Map<String, dynamic> json) =>
      _$SyncedActivityModelFromJson(json);

  final String id;
  final IntegrationProvider provider;
  final GoalSport sport;
  final DateTime startedAt;
  final int minutes;
  final double? distanceKm;
  final int? elevationM;
  final bool indoor;

  Map<String, dynamic> toJson() => _$SyncedActivityModelToJson(this);

  SyncedActivity toEntity() => SyncedActivity(
    id: id,
    provider: provider,
    sport: sport,
    startedAt: startedAt,
    minutes: minutes,
    distanceKm: distanceKm,
    elevationM: elevationM,
    indoor: indoor,
  );
}

/// Respuesta de sincronizar: la conexión al día y lo importado.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class SyncResponseModel {
  const SyncResponseModel({
    required this.connection,
    this.activities = const [],
  });

  factory SyncResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SyncResponseModelFromJson(json);

  final IntegrationConnectionModel connection;
  final List<SyncedActivityModel> activities;

  Map<String, dynamic> toJson() => _$SyncResponseModelToJson(this);
}
