import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/social_change.dart';
import '../../../domain/entities/social_page.dart';
import '../../../domain/entities/social_post.dart';
import '../../../domain/usecases/get_athlete_posts.dart';
import '../../../domain/usecases/get_feed_page.dart';
import '../../../domain/usecases/get_my_posts.dart';
import '../../../domain/usecases/watch_social.dart';

part 'post_list_event.dart';
part 'post_list_state.dart';

/// Lista de publicaciones con cursor: carga, carga más al llegar al final,
/// refresca y refleja los cambios de las demás pantallas.
///
/// Nunca hay dos cargas de más a la vez, ni publicaciones repetidas; si se
/// cambia el filtro o se refresca, la respuesta vieja se descarta.
sealed class PostListBloc extends Bloc<PostListEvent, PostListState> {
  PostListBloc({required WatchSocial watchSocial})
    : _watchSocial = watchSocial,
      super(const PostListState()) {
    on<PostListStarted>((e, emit) => _load(emit, fresh: true));
    on<PostListRetried>((e, emit) => _load(emit, fresh: true));
    on<PostListRefreshed>((e, emit) => _load(emit));
    on<PostListFilterChanged>((e, emit) {
      if (e.filter == state.filter) return null;
      emit(state.copyWith(filter: e.filter));
      return _load(emit, fresh: true);
    });
    on<PostListMoreRequested>(_onMore);
    on<_PostListChanged>(_onChanged);
    _changes = watchSocial().listen((c) => add(_PostListChanged(c)));
  }

  final WatchSocial _watchSocial;
  late final StreamSubscription<SocialChange> _changes;

  String? myId() => _watchSocial.me?.id;

  /// Cambia en cada carga desde el principio: descarta respuestas viejas.
  int _generation = 0;

  /// Las que se quitaron de esta lista: si se deshace, vuelven aquí.
  final Set<String> _taken = {};

  Future<Result<PostPage>> fetch(FeedFilter filter, String? cursor);

  /// Una publicación nueva entra en esta lista.
  bool accepts(SocialPost post, FeedFilter filter);

  /// Cuando cambia a quién sigo hay que volver a pedir la lista.
  bool reloadsOnFollow(String athleteId);

  /// Con [fresh] se ven los esqueletos; sin él, lo cargado sigue a la vista
  /// y se conserva si falla.
  Future<void> _load(Emitter<PostListState> emit, {bool fresh = false}) async {
    final generation = ++_generation;
    final keep = !fresh && state.status == PostListStatus.ready;
    emit(
      state.copyWith(
        status: keep ? null : PostListStatus.loading,
        posts: keep ? null : const [],
        refreshing: true,
        moreStatus: MoreStatus.idle,
      ),
    );
    final r = await fetch(state.filter, null);
    if (generation != _generation) return;
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: PostListStatus.ready,
            posts: value.items,
            cursor: () => value.nextCursor,
            followsAnyone: value.followsAnyone,
            refreshing: false,
            paged: false,
          ),
        );
      case Err():
        emit(
          state.copyWith(
            status: keep ? null : PostListStatus.failure,
            refreshing: false,
            refreshFailedId: keep ? state.refreshFailedId + 1 : null,
          ),
        );
    }
  }

  Future<void> _onMore(
    PostListMoreRequested e,
    Emitter<PostListState> emit,
  ) async {
    if (state.status != PostListStatus.ready ||
        state.refreshing ||
        !state.hasMore ||
        state.moreStatus == MoreStatus.loading) {
      return;
    }
    final generation = _generation;
    emit(state.copyWith(moreStatus: MoreStatus.loading));
    final r = await fetch(state.filter, state.cursor);
    if (generation != _generation) return;
    switch (r) {
      case Ok(:final value):
        final known = {for (final p in state.posts) p.id};
        emit(
          state.copyWith(
            posts: [
              ...state.posts,
              for (final p in value.items)
                if (known.add(p.id)) p,
            ],
            cursor: () => value.nextCursor,
            moreStatus: MoreStatus.idle,
            paged: true,
          ),
        );
      case Err():
        emit(state.copyWith(moreStatus: MoreStatus.failure));
    }
  }

  Future<void>? _onChanged(_PostListChanged e, Emitter<PostListState> emit) {
    final posts = state.posts;
    switch (e.change) {
      case PostChanged(:final post):
        if (posts.any((p) => p.id == post.id)) {
          emit(
            state.copyWith(
              posts: [for (final p in posts) p.id == post.id ? post : p],
            ),
          );
        }
      case PostAdded(:final post):
        if (state.status == PostListStatus.ready &&
            posts.every((p) => p.id != post.id) &&
            accepts(post, state.filter)) {
          emit(
            state.copyWith(
              posts: [...posts, post]
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
            ),
          );
        }
      case PostRemoved(:final postId):
        if (posts.any((p) => p.id == postId)) _taken.add(postId);
        emit(state.copyWith(posts: [...posts.where((p) => p.id != postId)]));
      case AthleteBlocked(:final athleteId):
        emit(
          state.copyWith(
            posts: [...posts.where((p) => p.author.id != athleteId)],
          ),
        );
      case AthleteUnblocked():
        return _load(emit);
      case AthleteChanged(:final athlete, :final confirmed):
        if (confirmed && reloadsOnFollow(athlete.id)) return _load(emit);
      case CountsChanged():
        break;
    }
    return null;
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}

/// «Feed social»: la gente que sigo, con los filtros de los chips.
final class SocialFeedBloc extends PostListBloc {
  SocialFeedBloc({required this._getFeed, required super.watchSocial});

  final GetFeedPage _getFeed;

  @override
  Future<Result<PostPage>> fetch(FeedFilter filter, String? cursor) =>
      _getFeed(FeedQuery(filter: filter, cursor: cursor));

  /// Solo vuelven las que ya estaban aquí (deshacer ocultar): lo mío va en
  /// «Mi feed», y lo de quien no sigo, en su perfil.
  @override
  bool accepts(SocialPost post, FeedFilter filter) =>
      _taken.contains(post.id) &&
      switch (filter) {
        FeedFilter.all => true,
        FeedFilter.clubs => post.clubs.isNotEmpty,
        FeedFilter.cycling => post.sport == PostSport.cycling,
        FeedFilter.running => post.sport == PostSport.running,
      };

  @override
  bool reloadsOnFollow(String athleteId) => true;
}

/// «Mi feed»: mis publicaciones.
final class MyFeedBloc extends PostListBloc {
  MyFeedBloc({required this._getMyPosts, required super.watchSocial});

  final GetMyPosts _getMyPosts;

  @override
  Future<Result<PostPage>> fetch(FeedFilter filter, String? cursor) =>
      _getMyPosts(cursor);

  @override
  bool accepts(SocialPost post, FeedFilter filter) => post.author.id == myId();

  @override
  bool reloadsOnFollow(String athleteId) => false;
}

/// Publicaciones del perfil público de [athleteId].
final class AthletePostsBloc extends PostListBloc {
  AthletePostsBloc({
    required this.athleteId,
    required this._getPosts,
    required super.watchSocial,
  });

  final String athleteId;
  final GetAthletePosts _getPosts;

  @override
  Future<Result<PostPage>> fetch(FeedFilter filter, String? cursor) =>
      _getPosts(AthletePostsQuery(athleteId, cursor: cursor));

  @override
  bool accepts(SocialPost post, FeedFilter filter) =>
      post.author.id == athleteId;

  /// Un perfil «solo seguidores» se abre al seguirlo.
  @override
  bool reloadsOnFollow(String id) => id == athleteId;
}
