// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSessionModel _$AuthSessionModelFromJson(Map<String, dynamic> json) =>
    AuthSessionModel(
      status: $enumDecode(_$AuthStatusModelEnumMap, json['status']),
      user: json['user'] == null
          ? null
          : AuthUserModel.fromJson(json['user'] as Map<String, dynamic>),
      pendingEmail: json['pending_email'] as String?,
      reactivableUntil: json['reactivable_until'] == null
          ? null
          : DateTime.parse(json['reactivable_until'] as String),
    );

Map<String, dynamic> _$AuthSessionModelToJson(AuthSessionModel instance) =>
    <String, dynamic>{
      'status': _$AuthStatusModelEnumMap[instance.status]!,
      'user': instance.user?.toJson(),
      'pending_email': instance.pendingEmail,
      'reactivable_until': instance.reactivableUntil?.toIso8601String(),
    };

const _$AuthStatusModelEnumMap = {
  AuthStatusModel.unauthenticated: 'unauthenticated',
  AuthStatusModel.pendingVerification: 'pending_verification',
  AuthStatusModel.termsPending: 'terms_pending',
  AuthStatusModel.deactivated: 'deactivated',
  AuthStatusModel.authenticated: 'authenticated',
};
