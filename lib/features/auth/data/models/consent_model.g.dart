// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConsentModel _$ConsentModelFromJson(Map<String, dynamic> json) => ConsentModel(
  type: json['type'] as String,
  action: json['action'] as String?,
  version: json['version'] as String?,
  at: json['at'] == null ? null : DateTime.parse(json['at'] as String),
  outdated: json['outdated'] as bool? ?? false,
);

Map<String, dynamic> _$ConsentModelToJson(ConsentModel instance) =>
    <String, dynamic>{
      'type': instance.type,
      'action': instance.action,
      'version': instance.version,
      'at': instance.at?.toIso8601String(),
      'outdated': instance.outdated,
    };
