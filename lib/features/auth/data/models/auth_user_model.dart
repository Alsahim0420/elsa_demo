import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/auth_user.dart';

part 'auth_user_model.g.dart';

/// Usuario tal como lo devuelve la API.
@JsonSerializable()
class AuthUserModel {
  const AuthUserModel({
    required this.id,
    required this.email,
    required this.name,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) =>
      _$AuthUserModelFromJson(json);

  final String id;
  final String email;
  final String name;

  Map<String, dynamic> toJson() => _$AuthUserModelToJson(this);

  AuthUser toEntity() => AuthUser(id: id, email: email, name: name);
}
