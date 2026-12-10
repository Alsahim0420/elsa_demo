import 'package:json_annotation/json_annotation.dart';

part 'cognito_tokens_model.g.dart';

/// Respuesta de `POST /oauth2/token` de Cognito (y lo que se guarda en el
/// almacenamiento seguro).
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class CognitoTokensModel {
  const CognitoTokensModel({
    required this.idToken,
    required this.accessToken,
    this.refreshToken,
    this.expiresIn,
    this.tokenType,
  });

  factory CognitoTokensModel.fromJson(Map<String, dynamic> json) =>
      _$CognitoTokensModelFromJson(json);

  final String idToken;
  final String accessToken;

  /// Cognito no lo repite al refrescar: se conserva el anterior.
  final String? refreshToken;
  final int? expiresIn;
  final String? tokenType;

  Map<String, dynamic> toJson() => _$CognitoTokensModelToJson(this);

  /// Une la respuesta de un refresh con el refresh token que ya había.
  CognitoTokensModel keepRefreshToken(String? previous) => CognitoTokensModel(
    idToken: idToken,
    accessToken: accessToken,
    refreshToken: refreshToken ?? previous,
    expiresIn: expiresIn,
    tokenType: tokenType,
  );
}
