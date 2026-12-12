import '../../../profile/domain/entities/profile.dart';

/// Deportista: fila de «Descubrir deportistas» y perfil público.
class Athlete {
  const Athlete({
    required this.id,
    required this.name,
    this.photoUrl,
    this.level,
    this.country = '',
    this.following = 0,
    this.followers = 0,
    this.isFollowing = false,
    this.visibility = ProfileVisibility.public,
  });

  final String id;
  final String name;
  final String? photoUrl;
  final SportLevel? level;
  final String country;
  final int following;
  final int followers;

  /// Yo lo sigo.
  final bool isFollowing;
  final ProfileVisibility visibility;

  /// Nombre, conteos y «Seguir» los ve cualquiera; las actividades de un
  /// perfil «solo seguidores», solo quien lo sigue.
  bool get canSeePosts => visibility == ProfileVisibility.public || isFollowing;

  Athlete withFollowing(bool value) => value == isFollowing
      ? this
      : Athlete(
          id: id,
          name: name,
          photoUrl: photoUrl,
          level: level,
          country: country,
          following: following,
          followers: (followers + (value ? 1 : -1)).clamp(0, 1 << 31).toInt(),
          isFollowing: value,
          visibility: visibility,
        );
}

/// A cuántos sigo y cuántos me siguen (Mi Perfil).
class SocialCounts {
  const SocialCounts({this.following = 0, this.followers = 0});

  final int following;
  final int followers;

  @override
  bool operator ==(Object other) =>
      other is SocialCounts &&
      other.following == following &&
      other.followers == followers;

  @override
  int get hashCode => Object.hash(following, followers);
}
