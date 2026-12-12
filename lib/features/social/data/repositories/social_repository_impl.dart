import '../../../../core/domain/person_ref.dart';
import '../../../../core/domain/cursor_page.dart';

import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/athlete.dart';
import '../../domain/entities/post_comment.dart';
import '../../domain/entities/report_reason.dart';
import '../../domain/entities/social_change.dart';
import '../../domain/entities/social_failure.dart';
import '../../domain/entities/social_page.dart';
import '../../domain/entities/social_post.dart';
import '../../domain/repositories/social_repository.dart';
import '../datasources/post_photo_source.dart';
import '../datasources/social_exception.dart';
import '../datasources/social_remote_data_source.dart';
import '../models/social_models.dart';

/// Guarda en memoria lo último que se sabe de cada publicación y persona
/// para que los cambios optimistas partan del mismo dato en todas las
/// pantallas. Al cambiar de cuenta se olvida todo.
class SocialRepositoryImpl implements SocialRepository {
  SocialRepositoryImpl({
    required this._remote,
    required this._photos,
    required this._viewer,
  });

  final SocialRemoteDataSource _remote;
  final PostPhotoSource _photos;
  final PersonRef? Function() _viewer;
  final _changes = StreamController<SocialChange>.broadcast();

  String? _owner;
  final Map<String, SocialPost> _posts = {};
  final Map<String, Athlete> _athletes = {};
  final Set<String> _removed = {};
  final Set<String> _blocked = {};
  SocialCounts? _counts;

  /// Con un envío en curso: lo que llegue del servidor no pisa lo local.
  final Set<String> _liking = {};
  final Set<String> _following = {};

  @override
  Stream<SocialChange> get changes => _changes.stream;

  @override
  PersonRef? get me => _viewer();

  PersonRef _me() {
    final me = _viewer();
    if (me == null) throw const SocialFailure(SocialFailureType.notLoaded);
    if (_owner != me.id) {
      _owner = me.id;
      _posts.clear();
      _athletes.clear();
      _removed.clear();
      _blocked.clear();
      _counts = null;
    }
    return me;
  }

  static SocialFailure _failure(Object e, SocialFailureType fallback) =>
      switch (e) {
        SocialFailure() => e,
        SocialException(:final code) => SocialFailure(switch (code) {
          SocialException.offline => SocialFailureType.offline,
          SocialException.notFound => SocialFailureType.notFound,
          SocialException.alreadyShared => SocialFailureType.alreadyShared,
          SocialException.photoUnavailable =>
            SocialFailureType.photoUnavailable,
          _ => fallback,
        }),
        _ => const SocialFailure(SocialFailureType.unknown),
      };

  Future<Result<T>> _run<T>(
    Future<T> Function(PersonRef me) action,
    SocialFailureType fallback,
  ) async {
    try {
      return Ok(await action(_me()));
    } catch (e) {
      return Err(_failure(e, fallback));
    }
  }

  /// Aplica un cambio ya mismo con [apply]; si [send] falla, [revert].
  Future<Result<void>> _optimistic({
    required void Function() apply,
    required Future<void> Function() send,
    required void Function() revert,
  }) async {
    try {
      _me();
      apply();
    } catch (e) {
      return Err(_failure(e, SocialFailureType.saveFailed));
    }
    try {
      await send();
      return const Ok(null);
    } catch (e) {
      revert();
      return Err(_failure(e, SocialFailureType.saveFailed));
    }
  }

  SocialPost _store(SocialPost p) {
    final local = _posts[p.id];
    return _posts[p.id] = local != null && _liking.contains(p.id)
        ? p.copyWith(likes: local.likes, likedByMe: local.likedByMe)
        : p;
  }

  Athlete _storeAthlete(Athlete a) {
    final local = _athletes[a.id];
    return _athletes[a.id] = local != null && _following.contains(a.id)
        ? local
        : a;
  }

  void _publishPost(SocialPost p) {
    _posts[p.id] = p;
    _changes.add(PostChanged(p));
  }

  PostPage _toPage(PostPageModel m) => PostPage(
    items: [
      for (final x in m.items)
        if (!_removed.contains(x.id) && !_blocked.contains(x.author.id))
          _store(x.toEntity()),
    ],
    nextCursor: m.nextCursor,
    followsAnyone: m.followsAnyone,
  );

  @override
  Future<Result<PostPage>> getFeed({
    FeedFilter filter = FeedFilter.all,
    String? cursor,
  }) => _run(
    (_) async => _toPage(await _remote.fetchFeed(filter, cursor: cursor)),
    SocialFailureType.loadFailed,
  );

  @override
  Future<Result<PostPage>> getMyPosts({String? cursor}) => _run(
    (me) async => _toPage(
      await _remote.fetchMyPosts(
        PostAuthorModel.fromEntity(me),
        cursor: cursor,
      ),
    ),
    SocialFailureType.loadFailed,
  );

  @override
  Future<Result<PostPage>> getAthletePosts(
    String athleteId, {
    String? cursor,
  }) => _run(
    (_) async =>
        _toPage(await _remote.fetchAthletePosts(athleteId, cursor: cursor)),
    SocialFailureType.loadFailed,
  );

  @override
  Future<Result<SocialPost>> getPost(String postId) => _run((_) async {
    const gone = SocialFailure(SocialFailureType.notFound);
    if (_removed.contains(postId)) throw gone;
    final p = (await _remote.fetchPost(postId)).toEntity();
    if (_blocked.contains(p.author.id)) throw gone;
    final stored = _store(p);
    _publishPost(stored);
    return stored;
  }, SocialFailureType.loadFailed);

  /// Envía [read] hasta que el servidor quede como la pantalla: si la
  /// persona toca varias veces seguidas, gana lo último.
  Future<Result<void>> _sync(
    Set<String> busy,
    String id, {
    required bool confirmed,
    required bool Function() read,
    required Future<void> Function(bool value) send,
    required void Function(bool value) restore,
  }) async {
    if (!busy.add(id)) return const Ok(null);
    var server = confirmed;
    try {
      while (read() != server) {
        final target = read();
        await send(target);
        server = target;
      }
      return const Ok(null);
    } catch (e) {
      restore(server);
      return Err(_failure(e, SocialFailureType.saveFailed));
    } finally {
      busy.remove(id);
    }
  }

  @override
  Future<Result<void>> setLiked(String postId, bool liked) async {
    final p = _posts[postId];
    if (p == null) return const Err(SocialFailure(SocialFailureType.notFound));
    if (p.likedByMe != liked) _publishPost(p.withLike(liked));
    return _sync(
      _liking,
      postId,
      confirmed: p.likedByMe,
      read: () => _posts[postId]?.likedByMe ?? liked,
      send: (v) => _remote.setLiked(postId, liked: v),
      restore: (v) {
        final now = _posts[postId];
        if (now != null) _publishPost(now.withLike(v));
      },
    );
  }

  @override
  Future<Result<SocialPost>> createPost(PostDraft draft) => _run((me) async {
    final m = await _remote.createPost(
      PostAuthorModel.fromEntity(me),
      CreatePostRequestModel.fromEntity(draft),
    );
    final p = _store(m.toEntity());
    _changes.add(PostAdded(p));
    return p;
  }, SocialFailureType.saveFailed);

  @override
  Future<Result<void>> setVisibility(
    String postId,
    ActivityVisibility value,
  ) async {
    final before = _posts[postId];
    if (before == null) {
      return const Err(SocialFailure(SocialFailureType.notFound));
    }
    void put(ActivityVisibility v) =>
        _publishPost((_posts[postId] ?? before).copyWith(visibility: v));
    return _optimistic(
      apply: () => put(value),
      send: () => _remote.setVisibility(postId, value),
      revert: () => put(before.visibility),
    );
  }

  void _take(String postId) {
    _removed.add(postId);
    _changes.add(PostRemoved(postId));
  }

  void _giveBack(String postId) {
    _removed.remove(postId);
    final p = _posts[postId];
    if (p != null) _changes.add(PostAdded(p));
  }

  @override
  Future<Result<void>> deletePost(String postId) => _optimistic(
    apply: () => _take(postId),
    send: () => _remote.deletePost(postId),
    revert: () => _giveBack(postId),
  );

  @override
  Future<Result<void>> setHidden(String postId, bool hidden) => _optimistic(
    apply: () => hidden ? _take(postId) : _giveBack(postId),
    send: () => _remote.setHidden(postId, hidden: hidden),
    revert: () => hidden ? _giveBack(postId) : _take(postId),
  );

  @override
  Future<Result<String>> pickPhoto() =>
      _run((_) => _photos.pickAndUpload(), SocialFailureType.saveFailed);

  @override
  Future<Result<CursorPage<PostComment>>> getComments(
    String postId, {
    String? cursor,
  }) => _run((_) async {
    final page = (await _remote.fetchComments(
      postId,
      cursor: cursor,
    )).toEntity();
    return CursorPage(
      items: [
        for (final c in page.items)
          if (!_blocked.contains(c.author.id)) c,
      ],
      nextCursor: page.nextCursor,
    );
  }, SocialFailureType.loadFailed);

  void _countComment(String postId, int delta) {
    final p = _posts[postId];
    if (p != null) _publishPost(p.withCommentDelta(delta));
  }

  @override
  Future<Result<PostComment>> addComment(String postId, String text) async {
    PostComment? saved;
    final r = await _optimistic(
      apply: () => _countComment(postId, 1),
      send: () async => saved = (await _remote.addComment(
        PostAuthorModel.fromEntity(_me()),
        postId,
        text,
      )).toEntity(),
      revert: () => _countComment(postId, -1),
    );
    return switch (r) {
      Ok() => Ok(saved!),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> deleteComment(String postId, String commentId) =>
      _optimistic(
        apply: () => _countComment(postId, -1),
        send: () => _remote.deleteComment(postId, commentId),
        revert: () => _countComment(postId, 1),
      );

  @override
  Future<Result<Athlete>> getAthlete(String athleteId) => _run((_) async {
    if (_blocked.contains(athleteId)) {
      throw const SocialFailure(SocialFailureType.notFound);
    }
    return _storeAthlete((await _remote.fetchAthlete(athleteId)).toEntity());
  }, SocialFailureType.loadFailed);

  List<Athlete> _toAthletes(List<AthleteModel> all) => [
    for (final a in all)
      if (!_blocked.contains(a.id) && a.id != me?.id)
        _storeAthlete(a.toEntity()),
  ];

  @override
  Future<Result<List<Athlete>>> getSuggestedAthletes() => _run(
    (_) async => _toAthletes(await _remote.fetchSuggested()),
    SocialFailureType.loadFailed,
  );

  @override
  Future<Result<List<Athlete>>> searchAthletes(String query) => _run(
    (_) async => _toAthletes(await _remote.search(query)),
    SocialFailureType.loadFailed,
  );

  void _publishFollow(Athlete a, {bool confirmed = false}) {
    final before = _athletes[a.id];
    _athletes[a.id] = a;
    _changes.add(AthleteChanged(a, confirmed: confirmed));
    final counts = _counts;
    if (counts != null && before?.isFollowing != a.isFollowing) {
      _publishCounts(
        SocialCounts(
          following: counts.following + (a.isFollowing ? 1 : -1),
          followers: counts.followers,
        ),
      );
    }
  }

  void _publishCounts(SocialCounts c) {
    _counts = c;
    _changes.add(CountsChanged(c));
  }

  @override
  Future<Result<void>> setFollowing(String athleteId, bool following) async {
    final a = _athletes[athleteId];
    if (a == null) return const Err(SocialFailure(SocialFailureType.notFound));
    if (a.isFollowing != following) _publishFollow(a.withFollowing(following));
    final busy = _following.contains(athleteId);
    final r = await _sync(
      _following,
      athleteId,
      confirmed: a.isFollowing,
      read: () => _athletes[athleteId]?.isFollowing ?? following,
      send: (v) => _remote.setFollowing(athleteId, following: v),
      restore: (v) {
        final now = _athletes[athleteId];
        if (now != null) _publishFollow(now.withFollowing(v));
      },
    );
    final now = _athletes[athleteId];
    if (r is Ok && !busy && now != null) _publishFollow(now, confirmed: true);
    return r;
  }

  @override
  Future<Result<SocialCounts>> getMyCounts() => _run(
    (_) async => _counts = (await _remote.fetchMyCounts()).toEntity(),
    SocialFailureType.loadFailed,
  );

  @override
  Future<Result<void>> reportPost(String postId, ReportReason reason) =>
      _run((_) => _remote.report(postId, reason), SocialFailureType.saveFailed);

  @override
  Future<Result<void>> blockAthlete(String athleteId) async {
    final r = await _optimistic(
      apply: () {
        _blocked.add(athleteId);
        _changes.add(AthleteBlocked(athleteId));
      },
      send: () => _remote.block(athleteId),
      revert: () {
        _blocked.remove(athleteId);
        _changes.add(AthleteUnblocked(athleteId));
      },
    );
    // Bloquear también deja de seguir: los contadores cambian.
    if (r is Ok) {
      _athletes.remove(athleteId);
      if (await getMyCounts() case Ok(:final value)) _publishCounts(value);
    }
    return r;
  }
}
