// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cognito_tokens_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CognitoTokensModel _$CognitoTokensModelFromJson(Map<String, dynamic> json) =>
    CognitoTokensModel(
      idToken: json['id_token'] as String,
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
      expiresIn: (json['expires_in'] as num?)?.toInt(),
      tokenType: json['token_type'] as String?,
    );

Map<String, dynamic> _$CognitoTokensModelToJson(CognitoTokensModel instance) =>
    <String, dynamic>{
      'id_token': instance.idToken,
      'access_token': instance.accessToken,
      'refresh_token': ?instance.refreshToken,
      'expires_in': ?instance.expiresIn,
      'token_type': ?instance.tokenType,
    };
