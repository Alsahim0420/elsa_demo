import '../../../../core/domain/person_ref.dart';

/// Comentario de una publicación. Con [sending] aún no lo confirmó el
/// servidor.
class PostComment {
  const PostComment({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
    this.sending = false,
  });

  final String id;
  final PersonRef author;
  final String text;
  final DateTime createdAt;
  final bool sending;
}
