part of 'post_list_bloc.dart';

enum PostListStatus { loading, ready, failure }

/// Carga de la página siguiente.
enum MoreStatus { idle, loading, failure }

final class PostListState {
  const PostListState({
    this.status = PostListStatus.loading,
    this.filter = FeedFilter.all,
    this.posts = const [],
    this.cursor,
    this.followsAnyone = true,
    this.refreshing = false,
    this.moreStatus = MoreStatus.idle,
    this.paged = false,
    this.refreshFailedId = 0,
  });

  final PostListStatus status;
  final FeedFilter filter;
  final List<SocialPost> posts;
  final String? cursor;
  final bool followsAnyone;

  /// Hay una carga desde el principio en curso.
  final bool refreshing;
  final MoreStatus moreStatus;

  /// Ya se cargó más de una página: al terminar se avisa el fin.
  final bool paged;

  /// Sube cuando falla un refresco y se conserva lo que había.
  final int refreshFailedId;

  bool get hasMore => cursor != null;
  bool get isEmpty => status == PostListStatus.ready && posts.isEmpty;

  PostListState copyWith({
    PostListStatus? status,
    FeedFilter? filter,
    List<SocialPost>? posts,
    String? Function()? cursor,
    bool? followsAnyone,
    bool? refreshing,
    MoreStatus? moreStatus,
    bool? paged,
    int? refreshFailedId,
  }) => PostListState(
    status: status ?? this.status,
    filter: filter ?? this.filter,
    posts: posts ?? this.posts,
    cursor: cursor != null ? cursor() : this.cursor,
    followsAnyone: followsAnyone ?? this.followsAnyone,
    refreshing: refreshing ?? this.refreshing,
    moreStatus: moreStatus ?? this.moreStatus,
    paged: paged ?? this.paged,
    refreshFailedId: refreshFailedId ?? this.refreshFailedId,
  );
}
