import 'social_post.dart';

/// Filtros del feed social (chips de FEED-002).
enum FeedFilter { all, clubs, cycling, running }

/// Una página de una lista con cursor. Sin [nextCursor] no hay más.
class SocialPage<T> {
  const SocialPage({this.items = const [], this.nextCursor});

  final List<T> items;
  final String? nextCursor;

  bool get hasMore => nextCursor != null;
}

/// Página de publicaciones. [followsAnyone] separa los dos vacíos de
/// FEED-004: «Sin seguidos» y «Seguidos sin actividades».
class PostPage extends SocialPage<SocialPost> {
  const PostPage({super.items, super.nextCursor, this.followsAnyone = true});

  final bool followsAnyone;
}
