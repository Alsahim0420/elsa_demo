import 'package:json_annotation/json_annotation.dart';

part 'consent_model.g.dart';

/// Un tipo de consentimiento de `GET /v1/account/consents`: lo último que
/// hizo la persona junto a la versión vigente.
///
/// Nombres de campos por confirmar con backend (el contrato no trae
/// ejemplos de respuesta).
@JsonSerializable(fieldRename: FieldRename.snake)
class ConsentModel {
  const ConsentModel({
    required this.type,
    this.action,
    this.version,
    this.at,
    this.outdated = false,
  });

  factory ConsentModel.fromJson(Map<String, dynamic> json) =>
      _$ConsentModelFromJson(json);

  /// Lee `{"items": [...]}` (o la lista sola). Lo que no se entiende se
  /// ignora: un formato distinto no debe impedir entrar.
  static List<ConsentModel> listFrom(Object? json) {
    final items = json is Map<String, dynamic> ? json['items'] : json;
    if (items is! List) return const [];
    final list = <ConsentModel>[];
    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;
      try {
        list.add(ConsentModel.fromJson(item));
      } catch (_) {
        // Elemento con otro formato: se omite.
      }
    }
    return list;
  }

  /// `tos`, `privacy`, categorías de correo…
  final String type;

  /// `granted`, `withdrawn` o `null` si nunca hizo nada.
  final String? action;
  final String? version;
  final DateTime? at;

  /// Aceptó una versión que ya no está vigente: se muestran de nuevo.
  @JsonKey(defaultValue: false)
  final bool outdated;

  Map<String, dynamic> toJson() => _$ConsentModelToJson(this);

  /// Tipos que forman «Términos y Privacidad» (el resto, p. ej. correos,
  /// no bloquea la entrada). Por confirmar con backend: el contrato solo
  /// muestra `tos`.
  static const termsTypes = {'tos', 'privacy'};

  /// ¿Hay que (volver a) aceptarlo para seguir?
  bool get needsAcceptance =>
      termsTypes.contains(type) && (action != 'granted' || outdated);
}
