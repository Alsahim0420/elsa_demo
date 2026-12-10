import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

import 'auth_user_model.dart';

part 'id_token_claims_model.g.dart';

/// Claims del ID token de Cognito que usa la app.
///
/// La firma no se verifica en el cliente: el token llega directo de Cognito
/// por HTTPS y el backend debe validarlo con el JWKS antes de confiar en él.
@JsonSerializable(fieldRename: FieldRename.snake)
class IdTokenClaimsModel {
  const IdTokenClaimsModel({
    required this.sub,
    required this.exp,
    this.iss,
    this.aud,
    this.email,
    this.name,
    this.givenName,
    this.familyName,
  });

  factory IdTokenClaimsModel.fromJson(Map<String, dynamic> json) =>
      _$IdTokenClaimsModelFromJson(json);

  /// Lee el payload de un JWT. Lanza [FormatException] si no es válido.
  factory IdTokenClaimsModel.fromJwt(String token) {
    final parts = token.split('.');
    if (parts.length != 3) throw const FormatException('JWT inválido');
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    return IdTokenClaimsModel.fromJson(
      jsonDecode(payload) as Map<String, dynamic>,
    );
  }

  final String sub;

  /// Vencimiento en segundos desde epoch.
  final int exp;
  final String? iss;
  final String? aud;
  final String? email;
  final String? name;
  final String? givenName;
  final String? familyName;

  Map<String, dynamic> toJson() => _$IdTokenClaimsModelToJson(this);

  DateTime get expiresAt =>
      DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);

  /// ¿Vence antes de [margin] desde [now]?
  bool isExpired(
    DateTime now, {
    Duration margin = const Duration(minutes: 1),
  }) => !expiresAt.isAfter(now.toUtc().add(margin));

  /// Nombre visible: `name`, o nombre + apellido, o la parte local del
  /// correo (Apple puede no compartir el nombre).
  String get displayName {
    final full = [
      givenName,
      familyName,
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' ');
    if (name != null && name!.trim().isNotEmpty) return name!.trim();
    if (full.isNotEmpty) return full;
    return email?.split('@').first ?? '';
  }

  AuthUserModel toUser() =>
      AuthUserModel(id: sub, email: email ?? '', name: displayName);
}
