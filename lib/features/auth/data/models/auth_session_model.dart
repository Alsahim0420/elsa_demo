import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/auth_session.dart';
import 'auth_user_model.dart';

part 'auth_session_model.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum AuthStatusModel {
  unauthenticated,
  pendingVerification,
  termsPending,
  deactivated,
  authenticated,
}

/// Sesión tal como la devuelve la API.
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class AuthSessionModel {
  const AuthSessionModel({
    required this.status,
    this.user,
    this.pendingEmail,
    this.reactivableUntil,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionModelFromJson(json);

  final AuthStatusModel status;
  final AuthUserModel? user;
  final String? pendingEmail;
  final DateTime? reactivableUntil;

  Map<String, dynamic> toJson() => _$AuthSessionModelToJson(this);

  AuthSession toEntity() => AuthSession(
    status: switch (status) {
      AuthStatusModel.unauthenticated => AuthStatus.unauthenticated,
      AuthStatusModel.pendingVerification => AuthStatus.pendingVerification,
      AuthStatusModel.termsPending => AuthStatus.termsPending,
      AuthStatusModel.deactivated => AuthStatus.deactivated,
      AuthStatusModel.authenticated => AuthStatus.authenticated,
    },
    user: user?.toEntity(),
    pendingEmail: pendingEmail,
    reactivableUntil: reactivableUntil,
  );
}
