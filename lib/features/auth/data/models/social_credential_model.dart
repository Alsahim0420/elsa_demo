import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/social_provider.dart';

part 'social_credential_model.g.dart';

/// Credencial que entrega el SDK del proveedor y se envía a la API.
@JsonSerializable(fieldRename: FieldRename.snake)
class SocialCredentialModel {
  const SocialCredentialModel({required this.provider, required this.idToken});

  factory SocialCredentialModel.fromJson(Map<String, dynamic> json) =>
      _$SocialCredentialModelFromJson(json);

  final SocialProvider provider;
  final String idToken;

  Map<String, dynamic> toJson() => _$SocialCredentialModelToJson(this);
}
