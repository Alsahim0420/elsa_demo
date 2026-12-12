import '../../../profile/domain/entities/profile.dart';

/// Deporte de una actividad publicada.
enum PostSport { cycling, running }

/// Qué se publica: una actividad (Penpot) o, propuestos sin Penpot, un
/// texto o un logro.
enum PostKind { activity, text, achievement }

/// Qué se ve en el panel de la tarjeta (FEED-003): mapa, frecuencia
/// cardiaca o nada («Solo con cifras»).
enum PostVisual { none, route, heartRate }

/// Quien publica o comenta.
class PostAuthor {
  const PostAuthor({required this.id, required this.name, this.photoUrl});

  final String id;
  final String name;
  final String? photoUrl;
}

/// Cifras de una actividad. Solo las que se conocen; nada se inventa.
class ActivityFigures {
  const ActivityFigures({
    this.distanceKm,
    this.minutes,
    this.trimps,
    this.tss,
    this.elevationM,
    this.paceSecondsPerKm,
  });

  final double? distanceKm;
  final int? minutes;
  final int? trimps;

  /// Carga del plan (la traen las sesiones; no es lo mismo que TRIMPS).
  final int? tss;
  final int? elevationM;
  final int? paceSecondsPerKm;
}

/// Publicación del feed.
class SocialPost {
  const SocialPost({
    required this.id,
    required this.author,
    required this.kind,
    required this.createdAt,
    this.title = '',
    this.text = '',
    this.sport,
    this.visual = PostVisual.none,
    this.figures = const ActivityFigures(),
    this.photos = const [],
    this.clubs = const [],
    this.visibility = ActivityVisibility.everyone,
    this.likes = 0,
    this.comments = 0,
    this.likedByMe = false,
  });

  final String id;
  final PostAuthor author;
  final PostKind kind;
  final DateTime createdAt;
  final String title;
  final String text;
  final PostSport? sport;
  final PostVisual visual;
  final ActivityFigures figures;
  final List<String> photos;

  /// Clubes en los que se ve (filtro «Mis clubes»).
  final List<String> clubs;
  final ActivityVisibility visibility;
  final int likes;
  final int comments;
  final bool likedByMe;

  /// Cambia mi «me gusta» y ajusta el conteo (nunca dos veces).
  SocialPost withLike(bool liked) => liked == likedByMe
      ? this
      : copyWith(
          likedByMe: liked,
          likes: _atLeastZero(likes + (liked ? 1 : -1)),
        );

  SocialPost withCommentDelta(int delta) =>
      copyWith(comments: _atLeastZero(comments + delta));

  static int _atLeastZero(int v) => v < 0 ? 0 : v;

  SocialPost copyWith({
    ActivityVisibility? visibility,
    int? likes,
    int? comments,
    bool? likedByMe,
  }) => SocialPost(
    id: id,
    author: author,
    kind: kind,
    createdAt: createdAt,
    title: title,
    text: text,
    sport: sport,
    visual: visual,
    figures: figures,
    photos: photos,
    clubs: clubs,
    visibility: visibility ?? this.visibility,
    likes: likes ?? this.likes,
    comments: comments ?? this.comments,
    likedByMe: likedByMe ?? this.likedByMe,
  );
}

/// Lo que se va a publicar: una sesión hecha ([sessionId]) o un texto.
class PostDraft {
  const PostDraft({
    this.sessionId,
    this.sport,
    this.figures = const ActivityFigures(),
    this.title = '',
    this.text = '',
    this.visibility = ActivityVisibility.everyone,
  });

  final String? sessionId;
  final PostSport? sport;
  final ActivityFigures figures;
  final String title;
  final String text;
  final ActivityVisibility visibility;

  bool get isActivity => sessionId != null;

  PostDraft copyWith({
    String? title,
    String? text,
    ActivityVisibility? visibility,
  }) => PostDraft(
    sessionId: sessionId,
    sport: sport,
    figures: figures,
    title: title ?? this.title,
    text: text ?? this.text,
    visibility: visibility ?? this.visibility,
  );
}
