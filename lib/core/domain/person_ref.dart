/// Una persona en lo que hace con otras: quien publica o comenta, miembro
/// de un club, asistente a un evento, participante de un reto o de un chat.
class PersonRef {
  const PersonRef({required this.id, required this.name, this.photoUrl});

  final String id;
  final String name;
  final String? photoUrl;
}
