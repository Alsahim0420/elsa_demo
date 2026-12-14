import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/report_reason.dart';
import '../../domain/entities/social_page.dart';
import '../../domain/entities/social_post.dart';
import '../models/social_models.dart';
import 'social_exception.dart';
import 'social_remote_data_source.dart';

/// Servidor social simulado. Sirve igual para todas las cuentas de prueba
/// (la sesión de Google entra como Laura Gómez).
///
/// **Personas**
/// - Sigo a Ana Restrepo (`a-ana`), Carlos Mejía (`a-mejia`), Carlos Ríos
///   (`a-rios`) y Julián Mora (`a-julian`).
/// - Sugeridos: Andrés Rojas (`a-andres`), Valeria Cano (`a-valeria`) y
///   Sofía Duarte (`a-sofia`, perfil «solo seguidores»: sus actividades se
///   ven al seguirla).
///
/// **Feed** (26 publicaciones, de 10 en 10: tres páginas y fin)
/// - Con mapa, con frecuencia cardiaca y solo con cifras (FEED-003); «Fondo
///   suave» con cero me gusta.
/// - Propuestos: un texto, un logro, dos con foto (la segunda con una
///   dirección rota, para ver el error de imagen).
/// - «Subida a Patios» ([likeFailsId]): dar me gusta siempre falla y se
///   revierte.
/// - «Salida cancelada» ([deletedId]): al abrirla, «ya no está disponible».
/// - «Salida del club» tiene 14 comentarios (dos páginas).
///
/// **Para ver errores en el simulador**
/// - Un comentario con la palabra `fallar` no se envía.
/// - Buscar `fallar` en Descubrir da error.
///
/// **Para pruebas**: [failLoads], [failMore] (solo las páginas siguientes),
/// [failSaves], [followsNobody] («Sin seguidos») y [quiet] («Seguidos sin
/// actividades»).
class FakeSocialRemoteDataSource implements SocialRemoteDataSource {
  FakeSocialRemoteDataSource({
    this.latency = const Duration(milliseconds: 600),
    this.pageSize = 10,
    this.failLoads = false,
    this.failMore = false,
    this.failSaves = false,
    bool followsNobody = false,
    this.quiet = false,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _people = {for (final p in _seedPeople(followsNobody)) p.id: p};
    _seedPosts();
  }

  final Duration latency;
  final int pageSize;
  bool failLoads;
  bool failMore;
  bool failSaves;
  bool quiet;
  final DateTime Function() _now;

  static const likeFailsId = 'p-patios';
  static const deletedId = 'p-cancelada';
  static const clubPostId = 'p-club';
  static const failWord = 'fallar';

  /// Con los que ya sigo da los 128 de Mi Perfil (Penpot).
  static const _otherFollowing = 124;
  static const _followers = 214;

  late final Map<String, AthleteModel> _people;
  final List<SocialPostModel> _posts = [];
  final Map<String, List<PostCommentModel>> _comments = {};
  final Set<String> _hidden = {};
  final Set<String> _blocked = {};
  final Set<String> _shared = {};
  final Set<String> _mineSeeded = {};
  final List<(String, ReportReason)> reports = [];
  int _ids = 0;

  /// Cuántas páginas se pidieron (pruebas: no hay cargas repetidas).
  int pageRequests = 0;

  Future<void> _wait({bool fail = false}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (fail) throw const SocialException(SocialException.offline);
  }

  static List<AthleteModel> _seedPeople(bool nobody) {
    AthleteModel p(
      String id,
      String name, {
      bool follow = false,
      SportLevel level = SportLevel.intermediate,
      ProfileVisibility visibility = ProfileVisibility.public,
      int followers = 86,
    }) => AthleteModel(
      id: id,
      name: name,
      level: level,
      country: 'Colombia',
      following: 64,
      followers: followers,
      isFollowing: follow && !nobody,
      visibility: visibility,
    );
    return [
      p('a-ana', 'Ana Restrepo', follow: true, followers: 312),
      p('a-mejia', 'Carlos Mejía', follow: true),
      p('a-rios', 'Carlos Ríos', follow: true),
      p('a-julian', 'Julián Mora', follow: true, level: SportLevel.advanced),
      p('a-andres', 'Andrés Rojas', followers: 140),
      p('a-valeria', 'Valeria Cano', level: SportLevel.beginner),
      p(
        'a-sofia',
        'Sofía Duarte',
        visibility: ProfileVisibility.followers,
        followers: 41,
      ),
    ];
  }

  PostAuthorModel _author(String id) {
    final p = _people[id]!;
    return PostAuthorModel(id: id, name: p.name, photoUrl: p.photoUrl);
  }

  static const _ride = ActivityFiguresModel(
    distanceKm: 32.4,
    minutes: 69,
    trimps: 68,
    elevationM: 1240,
  );
  static const _run = ActivityFiguresModel(
    distanceKm: 13.3,
    minutes: 69,
    trimps: 68,
    paceSecondsPerKm: 312,
  );
  static const _club = 'Elsa Club';

  void _seedPosts() {
    final now = _now();
    void add(
      String id,
      String author,
      Duration ago, {
      PostKind kind = PostKind.activity,
      String title = '',
      String text = '',
      PostSport? sport = PostSport.cycling,
      PostVisual visual = PostVisual.none,
      ActivityFiguresModel figures = const ActivityFiguresModel(),
      List<String> photos = const [],
      List<String> clubs = const [],
      int likes = 0,
      int comments = 0,
    }) {
      _posts.add(
        SocialPostModel(
          id: id,
          author: _author(author),
          kind: kind,
          createdAt: now.subtract(ago),
          title: title,
          text: text,
          sport: sport,
          visual: visual,
          figures: figures,
          photos: photos,
          clubs: clubs,
          likes: likes,
        ),
      );
      _comments[id] = [
        for (var i = 0; i < comments; i++)
          PostCommentModel(
            id: '$id-c$i',
            author: _author(i.isEven ? 'a-julian' : 'a-rios'),
            text: _phrases[i % _phrases.length],
            createdAt: now.subtract(ago ~/ 2).add(Duration(minutes: i)),
          ),
      ];
    }

    add(
      'p-manana',
      'a-ana',
      const Duration(hours: 2),
      title: 'Rodada de la mañana',
      visual: PostVisual.route,
      figures: _ride,
      likes: 3,
      comments: 1,
    );
    add(
      'p-suave',
      'a-mejia',
      const Duration(hours: 5),
      title: 'Fondo suave',
      sport: PostSport.running,
      visual: PostVisual.heartRate,
      figures: _run,
    );
    add(
      clubPostId,
      'a-rios',
      const Duration(hours: 7),
      title: 'Salida del club',
      figures: _ride,
      clubs: const [_club],
      likes: 12,
      comments: 14,
    );
    add(
      'p-logro',
      'a-julian',
      const Duration(hours: 9),
      kind: PostKind.achievement,
      title: '1.000 km en el año',
      text: '¡Llegué a los primeros mil! Gracias a la grupeta.',
      sport: null,
      likes: 21,
      comments: 2,
    );
    add(
      'p-texto',
      'a-ana',
      const Duration(hours: 12),
      kind: PostKind.text,
      text:
          '¿Alguien para rodar el domingo por La Calera? Salimos a las 6:00 '
          'a. m., ritmo tranquilo.',
      sport: null,
      likes: 4,
      comments: 3,
    );
    add(
      'p-foto',
      'a-mejia',
      const Duration(hours: 20),
      title: 'Amanecer en el alto',
      figures: _ride,
      photos: const ['https://picsum.photos/id/146/900/600'],
      likes: 18,
    );
    add(
      likeFailsId,
      'a-rios',
      const Duration(days: 1),
      title: 'Subida a Patios',
      visual: PostVisual.route,
      figures: _ride,
      likes: 7,
    );
    add(
      deletedId,
      'a-julian',
      const Duration(days: 1, hours: 4),
      title: 'Salida cancelada',
      figures: _ride,
    );
    add(
      'p-foto-rota',
      'a-ana',
      const Duration(days: 2),
      title: 'Trote con vista',
      sport: PostSport.running,
      figures: _run,
      photos: const ['https://invalid.invalid/foto.jpg'],
      likes: 1,
    );
    const authors = ['a-ana', 'a-mejia', 'a-rios', 'a-julian'];
    for (var i = 0; i < 17; i++) {
      final run = i % 3 == 0;
      add(
        'p-x$i',
        authors[i % authors.length],
        Duration(days: 3 + i),
        title: run ? 'Trote ${i + 1}' : 'Rodada ${i + 1}',
        sport: run ? PostSport.running : PostSport.cycling,
        visual: PostVisual.values[i % PostVisual.values.length],
        figures: run ? _run : _ride,
        clubs: i % 4 == 1 ? const [_club] : const [],
        likes: i,
      );
    }
    for (final (id, who) in [
      ('p-andres', 'a-andres'),
      ('p-valeria', 'a-valeria'),
      ('p-sofia', 'a-sofia'),
    ]) {
      add(
        id,
        who,
        const Duration(hours: 3),
        title: 'Vuelta al embalse',
        visual: PostVisual.route,
        figures: _ride,
        likes: 5,
      );
    }
  }

  static const _phrases = [
    '¡Qué buena salida!',
    'Vas volando.',
    'La próxima voy.',
    '¿Qué ruta hiciste?',
  ];

  /// Las dos actividades propias de «Mi feed» (FEED-002, variante).
  void _seedMine(PostAuthorModel me) {
    if (!_mineSeeded.add(me.id)) return;
    final at = _now().subtract(const Duration(days: 1));
    _posts.addAll([
      SocialPostModel(
        id: 'mine-${me.id}-1',
        author: me,
        kind: PostKind.activity,
        createdAt: at,
        title: 'Mi rodada larga',
        sport: PostSport.cycling,
        visual: PostVisual.route,
        figures: const ActivityFiguresModel(
          distanceKm: 32.4,
          minutes: 69,
          trimps: 68,
          elevationM: 410,
        ),
        likes: 3,
      ),
      SocialPostModel(
        id: 'mine-${me.id}-2',
        author: me,
        kind: PostKind.activity,
        createdAt: at.subtract(const Duration(hours: 2)),
        title: 'Mi fondo suave',
        sport: PostSport.cycling,
        visual: PostVisual.heartRate,
        figures: const ActivityFiguresModel(
          distanceKm: 32.4,
          minutes: 69,
          trimps: 68,
          elevationM: 410,
        ),
      ),
    ]);
    _comments['mine-${me.id}-1'] = [
      PostCommentModel(
        id: 'mine-${me.id}-c0',
        author: _author('a-ana'),
        text: _phrases.first,
        createdAt: at.add(const Duration(hours: 1)),
      ),
    ];
  }

  // Ida y vuelta por JSON, como el servidor real.
  SocialPostModel _out(SocialPostModel p) => SocialPostModel.fromJson(
    p.toJson()..['comments'] = _comments[p.id]?.length ?? 0,
  );

  SocialPostModel _edit(
    String id, {
    int? likes,
    bool? likedByMe,
    ActivityVisibility? visibility,
  }) {
    final i = _posts.indexWhere((p) => p.id == id);
    if (i < 0) throw const SocialException(SocialException.notFound);
    final json = _posts[i].toJson();
    if (likes != null) json['likes'] = likes;
    if (likedByMe != null) json['liked_by_me'] = likedByMe;
    if (visibility != null) json['visibility'] = visibility.name;
    return _posts[i] = SocialPostModel.fromJson(json);
  }

  static String _key(SocialPostModel p) =>
      '${p.createdAt.microsecondsSinceEpoch.toString().padLeft(20, '0')}'
      '|${p.id}';

  /// El cursor es la fecha y el id de la última: aunque entren o salgan
  /// publicaciones, la página siguiente no repite ni se salta nada.
  PostPageModel _page(
    Iterable<SocialPostModel> source,
    String? cursor, {
    bool followsAnyone = true,
  }) {
    final all = source.toList()..sort((a, b) => _key(b).compareTo(_key(a)));
    final rest = cursor == null
        ? all
        : all.where((p) => _key(p).compareTo(cursor) < 0).toList();
    final items = rest.take(pageSize).toList();
    return PostPageModel(
      items: [for (final p in items) _out(p)],
      nextCursor: rest.length > items.length ? _key(items.last) : null,
      followsAnyone: followsAnyone,
    );
  }

  Future<void> _waitPage(String? cursor) {
    pageRequests++;
    return _wait(fail: failLoads || (failMore && cursor != null));
  }

  @override
  Future<PostPageModel> fetchFeed(FeedFilter filter, {String? cursor}) async {
    await _waitPage(cursor);
    final followed = {
      for (final p in _people.values)
        if (p.isFollowing) p.id,
    };
    return _page(
      _posts.where(
        (p) =>
            !quiet &&
            followed.contains(p.author.id) &&
            !_hidden.contains(p.id) &&
            switch (filter) {
              FeedFilter.all => true,
              FeedFilter.clubs => p.clubs.isNotEmpty,
              FeedFilter.cycling => p.sport == PostSport.cycling,
              FeedFilter.running => p.sport == PostSport.running,
            },
      ),
      cursor,
      followsAnyone: followed.isNotEmpty,
    );
  }

  @override
  Future<PostPageModel> fetchMyPosts(
    PostAuthorModel me, {
    String? cursor,
  }) async {
    await _waitPage(cursor);
    _seedMine(me);
    return _page(_posts.where((p) => p.author.id == me.id), cursor);
  }

  @override
  Future<PostPageModel> fetchAthletePosts(
    String athleteId, {
    String? cursor,
  }) async {
    await _waitPage(cursor);
    final person = await _person(athleteId);
    if (!person.toEntity().canSeePosts) return const PostPageModel();
    return _page(
      _posts.where((p) => p.author.id == athleteId && !_hidden.contains(p.id)),
      cursor,
    );
  }

  @override
  Future<SocialPostModel> fetchPost(String postId) async {
    await _wait(fail: failLoads);
    final p = _posts.where((p) => p.id == postId).firstOrNull;
    if (p == null || postId == deletedId) {
      throw const SocialException(SocialException.notFound);
    }
    return _out(p);
  }

  @override
  Future<void> setLiked(String postId, {required bool liked}) async {
    await _wait(fail: failSaves || postId == likeFailsId);
    final p = _posts.where((p) => p.id == postId).firstOrNull;
    if (p == null) throw const SocialException(SocialException.notFound);
    if (p.likedByMe == liked) return;
    _edit(postId, likedByMe: liked, likes: p.likes + (liked ? 1 : -1));
  }

  @override
  Future<SocialPostModel> createPost(
    PostAuthorModel me,
    CreatePostRequestModel request,
  ) async {
    await _wait(fail: failSaves);
    final session = request.sessionId;
    final achievement = request.achievementId;
    final shared = session ?? achievement;
    if (shared != null && !_shared.add('${me.id}/$shared')) {
      throw const SocialException(SocialException.alreadyShared);
    }
    final post = SocialPostModel(
      id: 'new-${_ids++}',
      author: me,
      kind: session != null
          ? PostKind.activity
          : achievement != null
          ? PostKind.achievement
          : PostKind.text,
      createdAt: _now(),
      title: request.title,
      text: request.text,
      sport: request.sport,
      figures: request.figures,
      visibility: request.visibility,
    );
    _posts.add(post);
    return _out(post);
  }

  @override
  Future<void> setVisibility(
    String postId,
    ActivityVisibility visibility,
  ) async {
    await _wait(fail: failSaves);
    _edit(postId, visibility: visibility);
  }

  @override
  Future<void> deletePost(String postId) async {
    await _wait(fail: failSaves);
    _posts.removeWhere((p) => p.id == postId);
  }

  @override
  Future<void> setHidden(String postId, {required bool hidden}) async {
    await _wait(fail: failSaves);
    hidden ? _hidden.add(postId) : _hidden.remove(postId);
  }

  @override
  Future<CommentPageModel> fetchComments(
    String postId, {
    String? cursor,
  }) async {
    await _waitPage(cursor);
    final all = _comments[postId] ?? const <PostCommentModel>[];
    final start = cursor == null
        ? 0
        : all.indexWhere((c) => c.id == cursor) + 1;
    final items = all.skip(start).take(pageSize).toList();
    return CommentPageModel(
      items: items,
      nextCursor: start + items.length < all.length ? items.last.id : null,
    );
  }

  @override
  Future<PostCommentModel> addComment(
    PostAuthorModel me,
    String postId,
    String text,
  ) async {
    await _wait(fail: failSaves || text.toLowerCase().contains(failWord));
    final c = PostCommentModel(
      id: 'c-${_ids++}',
      author: me,
      text: text,
      createdAt: _now(),
    );
    (_comments[postId] ??= []).add(c);
    return c;
  }

  @override
  Future<void> deleteComment(String postId, String commentId) async {
    await _wait(fail: failSaves);
    _comments[postId]?.removeWhere((c) => c.id == commentId);
  }

  Future<AthleteModel> _person(String id) async {
    final p = _people[id];
    if (p == null || _blocked.contains(id)) {
      throw const SocialException(SocialException.notFound);
    }
    return p;
  }

  @override
  Future<AthleteModel> fetchAthlete(String athleteId) async {
    await _wait(fail: failLoads);
    return _person(athleteId);
  }

  @override
  Future<List<AthleteModel>> fetchSuggested() async {
    await _wait(fail: failLoads);
    return [
      for (final p in _people.values)
        if (!p.isFollowing && !_blocked.contains(p.id)) p,
    ];
  }

  static String _plain(String v) {
    const from = 'áéíóúüñ', to = 'aeiouun';
    var out = v.toLowerCase();
    for (var i = 0; i < from.length; i++) {
      out = out.replaceAll(from[i], to[i]);
    }
    return out;
  }

  @override
  Future<List<AthleteModel>> search(String query) async {
    final q = _plain(query);
    await _wait(fail: failLoads || q == failWord);
    return [
      for (final p in _people.values)
        if (!_blocked.contains(p.id) && _plain(p.name).contains(q)) p,
    ];
  }

  @override
  Future<void> setFollowing(String athleteId, {required bool following}) async {
    await _wait(fail: failSaves);
    final p = await _person(athleteId);
    if (p.isFollowing == following) return;
    _people[athleteId] = AthleteModel.fromJson(
      p.toJson()
        ..['is_following'] = following
        ..['followers'] = p.followers + (following ? 1 : -1),
    );
  }

  @override
  Future<SocialCountsModel> fetchMyCounts() async {
    await _wait(fail: failLoads);
    return SocialCountsModel(
      following:
          _otherFollowing + _people.values.where((p) => p.isFollowing).length,
      followers: _followers,
    );
  }

  @override
  Future<void> report(String postId, ReportReason reason) async {
    await _wait(fail: failSaves);
    reports.add((postId, reason));
  }

  @override
  Future<void> block(String athleteId) async {
    await _wait(fail: failSaves);
    final p = await _person(athleteId);
    if (p.isFollowing) {
      _people[athleteId] = AthleteModel.fromJson(
        p.toJson()..['is_following'] = false,
      );
    }
    _blocked.add(athleteId);
    for (final list in _comments.values) {
      list.removeWhere((c) => c.author.id == athleteId);
    }
  }
}
