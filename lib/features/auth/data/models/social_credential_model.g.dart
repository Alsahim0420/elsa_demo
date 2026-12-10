// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_credential_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SocialCredentialModel _$SocialCredentialModelFromJson(
  Map<String, dynamic> json,
) => SocialCredentialModel(
  provider: $enumDecode(_$SocialProviderEnumMap, json['provider']),
  idToken: json['id_token'] as String,
);

Map<String, dynamic> _$SocialCredentialModelToJson(
  SocialCredentialModel instance,
) => <String, dynamic>{
  'provider': _$SocialProviderEnumMap[instance.provider]!,
  'id_token': instance.idToken,
};

const _$SocialProviderEnumMap = {
  SocialProvider.google: 'google',
  SocialProvider.apple: 'apple',
};
