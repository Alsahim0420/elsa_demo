// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'id_token_claims_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IdTokenClaimsModel _$IdTokenClaimsModelFromJson(Map<String, dynamic> json) =>
    IdTokenClaimsModel(
      sub: json['sub'] as String,
      exp: (json['exp'] as num).toInt(),
      iss: json['iss'] as String?,
      aud: json['aud'] as String?,
      email: json['email'] as String?,
      name: json['name'] as String?,
      givenName: json['given_name'] as String?,
      familyName: json['family_name'] as String?,
    );

Map<String, dynamic> _$IdTokenClaimsModelToJson(IdTokenClaimsModel instance) =>
    <String, dynamic>{
      'sub': instance.sub,
      'exp': instance.exp,
      'iss': instance.iss,
      'aud': instance.aud,
      'email': instance.email,
      'name': instance.name,
      'given_name': instance.givenName,
      'family_name': instance.familyName,
    };
