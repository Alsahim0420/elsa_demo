import 'athlete.dart';
import 'social_post.dart';

/// Cambio que deben reflejar a la vez el feed, el detalle y los perfiles.
sealed class SocialChange {
  const SocialChange();
}

/// Me gusta, conteo de comentarios o visibilidad.
final class PostChanged extends SocialChange {
  const PostChanged(this.post);
  final SocialPost post;
}

/// Publicación nueva, o que vuelve (deshacer ocultar, falló borrarla).
final class PostAdded extends SocialChange {
  const PostAdded(this.post);
  final SocialPost post;
}

/// Borrada u oculta.
final class PostRemoved extends SocialChange {
  const PostRemoved(this.postId);
  final String postId;
}

/// Seguir o dejar de seguir. Con [confirmed] ya lo aceptó el servidor y el
/// feed puede pedir lo nuevo.
final class AthleteChanged extends SocialChange {
  const AthleteChanged(this.athlete, {this.confirmed = false});
  final Athlete athlete;
  final bool confirmed;
}

/// Bloqueado: su contenido desaparece de todas partes.
final class AthleteBlocked extends SocialChange {
  const AthleteBlocked(this.athleteId);
  final String athleteId;
}

/// No se pudo bloquear: su contenido vuelve.
final class AthleteUnblocked extends SocialChange {
  const AthleteUnblocked(this.athleteId);
  final String athleteId;
}

/// Mis contadores (Mi Perfil).
final class CountsChanged extends SocialChange {
  const CountsChanged(this.counts);
  final SocialCounts counts;
}
