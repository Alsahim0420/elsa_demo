import '../../../../core/domain/cursor_page.dart';
import 'social_post.dart';

/// Filtros del feed social (chips de FEED-002).
enum FeedFilter { all, clubs, cycling, running }

/// Página de publicaciones. [followsAnyone] separa los dos vacíos de
/// FEED-004: «Sin seguidos» y «Seguidos sin actividades».
class PostPage extends CursorPage<SocialPost> {
  const PostPage({super.items, super.nextCursor, this.followsAnyone = true});

  final bool followsAnyone;
}
