/// Persona con cuenta en ELSA360.
class AuthUser {
  const AuthUser({required this.id, required this.email, required this.name});

  final String id;
  final String email;
  final String name;

  /// Primer nombre, para saludos («Buenas tardes, Laura»).
  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}
