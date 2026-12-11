// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracking_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrackingContactModel _$TrackingContactModelFromJson(
  Map<String, dynamic> json,
) => TrackingContactModel(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
);

Map<String, dynamic> _$TrackingContactModelToJson(
  TrackingContactModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
};

TrackingRecipientModel _$TrackingRecipientModelFromJson(
  Map<String, dynamic> json,
) => TrackingRecipientModel(
  phone: json['phone'] as String,
  name: json['name'] as String?,
  failed: json['failed'] as bool? ?? false,
);

Map<String, dynamic> _$TrackingRecipientModelToJson(
  TrackingRecipientModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'phone': instance.phone,
  'failed': instance.failed,
};

LiveTrackingModel _$LiveTrackingModelFromJson(Map<String, dynamic> json) =>
    LiveTrackingModel(
      id: json['id'] as String,
      recipients: (json['recipients'] as List<dynamic>)
          .map(
            (e) => TrackingRecipientModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      startedAt: DateTime.parse(json['started_at'] as String),
      heightM: (json['height_m'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$LiveTrackingModelToJson(LiveTrackingModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recipients': instance.recipients.map((e) => e.toJson()).toList(),
      'started_at': instance.startedAt.toIso8601String(),
      'height_m': instance.heightM,
    };
