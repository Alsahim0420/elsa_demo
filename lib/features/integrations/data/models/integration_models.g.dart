// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'integration_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntegrationConnectionModel _$IntegrationConnectionModelFromJson(
  Map<String, dynamic> json,
) => IntegrationConnectionModel(
  provider: $enumDecode(_$IntegrationProviderEnumMap, json['provider']),
  status:
      $enumDecodeNullable(_$IntegrationStatusEnumMap, json['status']) ??
      IntegrationStatus.disconnected,
  lastSyncAt: json['last_sync_at'] == null
      ? null
      : DateTime.parse(json['last_sync_at'] as String),
);

Map<String, dynamic> _$IntegrationConnectionModelToJson(
  IntegrationConnectionModel instance,
) => <String, dynamic>{
  'provider': _$IntegrationProviderEnumMap[instance.provider]!,
  'status': _$IntegrationStatusEnumMap[instance.status]!,
  'last_sync_at': instance.lastSyncAt?.toIso8601String(),
};

const _$IntegrationProviderEnumMap = {
  IntegrationProvider.garmin: 'garmin',
  IntegrationProvider.strava: 'strava',
  IntegrationProvider.polar: 'polar',
  IntegrationProvider.wahoo: 'wahoo',
  IntegrationProvider.hammerhead: 'hammerhead',
  IntegrationProvider.appleHealth: 'appleHealth',
};

const _$IntegrationStatusEnumMap = {
  IntegrationStatus.disconnected: 'disconnected',
  IntegrationStatus.connecting: 'connecting',
  IntegrationStatus.syncing: 'syncing',
  IntegrationStatus.connected: 'connected',
  IntegrationStatus.error: 'error',
  IntegrationStatus.permissionDenied: 'permissionDenied',
  IntegrationStatus.reconnectRequired: 'reconnectRequired',
};

SyncedActivityModel _$SyncedActivityModelFromJson(Map<String, dynamic> json) =>
    SyncedActivityModel(
      id: json['id'] as String,
      provider: $enumDecode(_$IntegrationProviderEnumMap, json['provider']),
      sport: $enumDecode(_$GoalSportEnumMap, json['sport']),
      startedAt: DateTime.parse(json['started_at'] as String),
      minutes: (json['minutes'] as num).toInt(),
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      elevationM: (json['elevation_m'] as num?)?.toInt(),
      indoor: json['indoor'] as bool? ?? false,
    );

Map<String, dynamic> _$SyncedActivityModelToJson(
  SyncedActivityModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'provider': _$IntegrationProviderEnumMap[instance.provider]!,
  'sport': _$GoalSportEnumMap[instance.sport]!,
  'started_at': instance.startedAt.toIso8601String(),
  'minutes': instance.minutes,
  'distance_km': instance.distanceKm,
  'elevation_m': instance.elevationM,
  'indoor': instance.indoor,
};

const _$GoalSportEnumMap = {
  GoalSport.cycling: 'cycling',
  GoalSport.running: 'running',
};

SyncResponseModel _$SyncResponseModelFromJson(Map<String, dynamic> json) =>
    SyncResponseModel(
      connection: IntegrationConnectionModel.fromJson(
        json['connection'] as Map<String, dynamic>,
      ),
      activities:
          (json['activities'] as List<dynamic>?)
              ?.map(
                (e) => SyncedActivityModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$SyncResponseModelToJson(SyncResponseModel instance) =>
    <String, dynamic>{
      'connection': instance.connection.toJson(),
      'activities': instance.activities.map((e) => e.toJson()).toList(),
    };
