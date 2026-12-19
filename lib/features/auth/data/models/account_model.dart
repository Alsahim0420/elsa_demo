import 'package:json_annotation/json_annotation.dart';

part 'account_model.g.dart';

/// Cuenta de `GET /v1/account`, `DELETE /v1/account` y
/// `POST /v1/account/reactivation`.
///
/// El contrato v0.27.0 no trae ejemplos de respuesta: los nombres de los
/// campos están por confirmar con backend. Todos son opcionales para que un
/// campo que no llegue no rompa la sesión (se completa con el ID token).
@JsonSerializable(fieldRename: FieldRename.snake)
class AccountModel {
  const AccountModel({
    this.id,
    this.email,
    this.fullName,
    this.status,
    this.deactivatedAt,
    this.graceEndsAt,
    this.signupCompletedAt,
  });

  /// Acepta la cuenta sola o envuelta en `{"account": {…}}`.
  factory AccountModel.fromResponse(Object? json) {
    if (json is! Map<String, dynamic>) return const AccountModel();
    final inner = json['account'];
    return AccountModel.fromJson(inner is Map<String, dynamic> ? inner : json);
  }

  factory AccountModel.fromJson(Map<String, dynamic> json) =>
      _$AccountModelFromJson(json);

  final String? id;
  final String? email;
  final String? fullName;

  /// `active` o `deactivated`.
  final String? status;
  final DateTime? deactivatedAt;

  /// Hasta cuándo se puede reactivar (30 días después de borrarla).
  final DateTime? graceEndsAt;
  final DateTime? signupCompletedAt;

  Map<String, dynamic> toJson() => _$AccountModelToJson(this);

  /// Días que el contrato da para reactivar una cuenta borrada.
  static const gracePeriod = Duration(days: 30);

  bool get isDeactivated => status == 'deactivated' || deactivatedAt != null;

  DateTime? get reactivableUntil =>
      graceEndsAt ?? deactivatedAt?.add(gracePeriod);
}
