// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountModel _$AccountModelFromJson(Map<String, dynamic> json) => AccountModel(
  id: json['id'] as String?,
  email: json['email'] as String?,
  fullName: json['full_name'] as String?,
  status: json['status'] as String?,
  deactivatedAt: json['deactivated_at'] == null
      ? null
      : DateTime.parse(json['deactivated_at'] as String),
  graceEndsAt: json['grace_ends_at'] == null
      ? null
      : DateTime.parse(json['grace_ends_at'] as String),
  signupCompletedAt: json['signup_completed_at'] == null
      ? null
      : DateTime.parse(json['signup_completed_at'] as String),
);

Map<String, dynamic> _$AccountModelToJson(AccountModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'full_name': instance.fullName,
      'status': instance.status,
      'deactivated_at': instance.deactivatedAt?.toIso8601String(),
      'grace_ends_at': instance.graceEndsAt?.toIso8601String(),
      'signup_completed_at': instance.signupCompletedAt?.toIso8601String(),
    };
