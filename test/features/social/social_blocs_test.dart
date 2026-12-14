import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/social/data/datasources/fake_social_remote_data_source.dart';
import 'package:app_elsa_360/features/social/domain/entities/report_reason.dart';
import 'package:app_elsa_360/features/social/domain/entities/social_failure.dart';
import 'package:app_elsa_360/features/social/domain/entities/social_page.dart';
import 'package:app_elsa_360/features/social/domain/entities/social_post.dart';
import 'package:app_elsa_360/features/social/domain/validators/social_validators.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/athlete/athlete_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/compose_post/compose_post_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/discover/discover_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/post_actions/post_actions_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/post_list/post_list_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'social_test_helpers.dart';

SocialPost _post(PostListState s, String id) =>
    s.posts.firstWhere((p) => p.id == id);

bool _has(PostListState s, String id) => s.posts.any((p) => p.id == id);

void main() {
  group('lista con cursor', () {
    test('primera carga, más y fin, sin repetidas', () async {
      final w = SocialWorld();
      final bloc = w.feed();
      var s = await w.open(bloc);
      expect(s.status, PostListStatus.ready);
      expect(s.posts, hasLength(10));
      expect(s.hasMore, isTrue);
      expect(s.paged, isFalse);

      s = await w.more(bloc);
      expect(s.posts, hasLength(20));
      s = await w.more(bloc);
      expect(s.posts, hasLength(26));
      expect(s.posts.map((p) => p.id).toSet(), hasLength(26));
      expect(s.hasMore, isFalse);
      expect(s.paged, isTrue);

      // Al final no se pide nada más.
      final requests = w.remote.pageRequests;
      bloc.add(const PostListMoreRequested());
      await Future<void>.delayed(Duration.zero);
      expect(w.remote.pageRequests, requests);
    });

    test('dos avisos de «final» a la vez hacen una sola carga', () async {
      // Con algo de espera: el segundo aviso llega a mitad de la carga.
      final w = SocialWorld(latency: const Duration(milliseconds: 5));
      final bloc = w.feed();
      await w.open(bloc);
      final wait = until(bloc.stream, (s) => s.posts.length == 20);
      bloc
        ..add(const PostListMoreRequested())
        ..add(const PostListMoreRequested());
      await wait;
      await Future<void>.delayed(Duration.zero);
      expect(w.remote.pageRequests, 2);
      expect(bloc.state.posts, hasLength(20));
    });

    test(
      'error al cargar más conserva lo cargado y «Reintentar» sigue',
      () async {
        final w = SocialWorld();
        final bloc = w.feed();
        await w.open(bloc);
        w.remote.failMore = true;
        var s = await w.more(bloc);
        expect(s.moreStatus, MoreStatus.failure);
        expect(s.posts, hasLength(10));

        w.remote.failMore = false;
        s = await w.more(bloc);
        expect(s.moreStatus, MoreStatus.idle);
        expect(s.posts, hasLength(20));
      },
    );

    test('refrescar vuelve al principio y reinicia el cursor', () async {
      final w = SocialWorld();
      final bloc = w.feed();
      final first = await w.open(bloc);
      await w.more(bloc);
      final wait = until(bloc.stream.skip(1), (s) => !s.refreshing);
      bloc.add(const PostListRefreshed());
      final s = await wait;
      expect(s.posts, hasLength(10));
      expect(s.cursor, first.cursor);
      expect(s.paged, isFalse);
    });

    test('refrescar sin conexión conserva la lista y avisa', () async {
      final w = SocialWorld();
      final bloc = w.feed();
      await w.open(bloc);
      w.remote.failLoads = true;
      final wait = until(bloc.stream, (s) => s.refreshFailedId == 1);
      bloc.add(const PostListRefreshed());
      final s = await wait;
      expect(s.status, PostListStatus.ready);
      expect(s.posts, hasLength(10));
    });

    test('error en la primera carga y «Reintentar»', () async {
      final w = SocialWorld();
      w.remote.failLoads = true;
      final bloc = w.feed();
      expect((await w.open(bloc)).status, PostListStatus.failure);
      w.remote.failLoads = false;
      final wait = until(bloc.stream, (s) => s.posts.isNotEmpty);
      bloc.add(const PostListRetried());
      expect((await wait).status, PostListStatus.ready);
    });

    test('los dos vacíos: sin seguidos y seguidos sin actividades', () async {
      final nobody = SocialWorld(followsNobody: true);
      var s = await nobody.open(nobody.feed());
      expect(s.isEmpty, isTrue);
      expect(s.followsAnyone, isFalse);

      final quiet = SocialWorld();
      quiet.remote.quiet = true;
      s = await quiet.open(quiet.feed());
      expect(s.isEmpty, isTrue);
      expect(s.followsAnyone, isTrue);
    });

    test('cambiar de filtro descarta la respuesta anterior', () async {
      final w = SocialWorld();
      final bloc = w.feed();
      await w.open(bloc);
      final wait = until(
        bloc.stream,
        (s) => s.filter == FeedFilter.clubs && !s.refreshing,
      );
      bloc
        ..add(const PostListFilterChanged(FeedFilter.running))
        ..add(const PostListFilterChanged(FeedFilter.clubs));
      final s = await wait;
      await Future<void>.delayed(Duration.zero);
      expect(s.posts, isNotEmpty);
      expect(bloc.state.posts.every((p) => p.clubs.isNotEmpty), isTrue);
    });
  });

  group('me gusta', () {
    test('al instante, y el mismo conteo en feed, detalle y perfil', () async {
      final w = SocialWorld();
      final feed = w.feed(), profile = w.athletePosts('a-ana');
      final detail = w.detail(), actions = w.actions();
      final before = _post(await w.open(feed), 'p-manana');
      await w.open(profile);
      final ready = until(
        detail.stream,
        (s) => s.status == PostDetailStatus.ready,
      );
      detail.add(const PostDetailStarted('p-manana'));
      await ready;

      bool liked(PostListState s) => _post(s, 'p-manana').likedByMe;
      final waits = (
        until(feed.stream, liked),
        until(profile.stream, liked),
        until(detail.stream, (s) => s.post!.likedByMe),
      );
      actions.add(PostLikeToggled(before));
      final (a, b, c) = await waits.wait;
      expect(_post(a, 'p-manana').likes, before.likes + 1);
      expect(_post(b, 'p-manana').likes, before.likes + 1);
      expect(c.post!.likes, before.likes + 1);
      expect(actions.state.noticeId, 0);
    });

    test('si falla se revierte y avisa', () async {
      final w = SocialWorld();
      final feed = w.feed(), actions = w.actions();
      const id = FakeSocialRemoteDataSource.likeFailsId;
      final before = _post(await w.open(feed), id);
      final up = until(feed.stream, (s) => _post(s, id).likedByMe);
      final back = until(
        feed.stream.skipWhile((s) => !_post(s, id).likedByMe),
        (s) => !_post(s, id).likedByMe,
      );
      final notice = until(actions.stream, (s) => s.noticeId == 1);
      actions.add(PostLikeToggled(before));
      expect(_post(await up, id).likes, before.likes + 1);
      expect(_post(await back, id).likes, before.likes);
      expect((await notice).notice, PostNotice.likeFailed);
    });
  });

  group('detalle y comentarios', () {
    Future<PostDetailBloc> open(SocialWorld w, String id) async {
      final bloc = w.detail();
      final wait = until(
        bloc.stream,
        (s) =>
            s.status != PostDetailStatus.loading &&
            (s.status != PostDetailStatus.ready ||
                s.comments.isNotEmpty ||
                s.commentsStatus == CommentsStatus.failure),
      );
      bloc.add(PostDetailStarted(id));
      await wait;
      return bloc;
    }

    test('comentarios en páginas', () async {
      final w = SocialWorld();
      final bloc = await open(w, FakeSocialRemoteDataSource.clubPostId);
      expect(bloc.state.comments, hasLength(10));
      final wait = until(bloc.stream, (s) => s.comments.length == 14);
      bloc.add(const PostCommentsMoreRequested());
      expect((await wait).commentsCursor, isNull);
    });

    test('comentar: vacío muestra el error; con texto sale al instante y '
        'sube el conteo', () async {
      final w = SocialWorld();
      final feed = w.feed();
      await w.open(feed);
      final bloc = await open(w, 'p-manana');
      final error = until(bloc.stream, (s) => s.visibleError != null);
      bloc.add(const PostCommentSubmitted());
      expect((await error).visibleError, SocialFieldError.empty);

      final sending = until(
        bloc.stream,
        (s) => s.comments.isNotEmpty && s.comments.last.sending,
      );
      final sent = until(
        bloc.stream,
        (s) => s.comments.length == 2 && !s.comments.last.sending,
      );
      final counted = until(
        feed.stream,
        (s) => _post(s, 'p-manana').comments == 2,
      );
      bloc
        ..add(const PostCommentChanged(' ¡Grande! '))
        ..add(const PostCommentSubmitted());
      expect((await sending).text, isEmpty);
      expect((await sent).comments.last.text, '¡Grande!');
      await counted;
    });

    test('si el comentario falla, vuelve el texto y baja el conteo', () async {
      final w = SocialWorld();
      final bloc = await open(w, 'p-manana');
      final wait = until(bloc.stream, (s) => s.noticeId == 1);
      bloc
        ..add(const PostCommentChanged('esto va a fallar'))
        ..add(const PostCommentSubmitted());
      final s = await wait;
      expect(s.notice, PostDetailNotice.commentFailed);
      expect(s.text, 'esto va a fallar');
      expect(s.comments, hasLength(1));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.post!.comments, 1);
    });

    test('borrar mi comentario', () async {
      final w = SocialWorld();
      final bloc = await open(w, 'p-manana');
      final sent = until(
        bloc.stream,
        (s) => s.comments.length == 2 && !s.comments.last.sending,
      );
      bloc
        ..add(const PostCommentChanged('hola'))
        ..add(const PostCommentSubmitted());
      final id = (await sent).comments.last.id;
      final gone = until(bloc.stream, (s) => s.post!.comments == 1);
      bloc.add(PostCommentDeleted(id));
      expect((await gone).comments, hasLength(1));
    });

    test('una publicación borrada dice que ya no está', () async {
      final w = SocialWorld();
      final bloc = await open(w, FakeSocialRemoteDataSource.deletedId);
      expect(bloc.state.status, PostDetailStatus.unavailable);
    });
  });

  group('seguir, bloquear, ocultar, reportar y borrar', () {
    test('seguir a un sugerido: la fila cambia y sus actividades entran al '
        'feed; dejar de seguir las quita', () async {
      final w = SocialWorld();
      final feed = w.feed(), discover = w.discover(), actions = w.actions();
      await w.open(feed);
      final ready = until(
        discover.stream,
        (s) => s.status == DiscoverStatus.ready,
      );
      discover.add(const DiscoverStarted());
      expect((await ready).athletes, hasLength(3));

      var row = until(
        discover.stream,
        (s) => s.athletes.any((a) => a.id == 'a-andres' && a.isFollowing),
      );
      var list = until(feed.stream, (s) => _has(s, 'p-andres'));
      actions.add(const AthleteFollowChanged('a-andres', following: true));
      expect((await row).athletes, hasLength(3));
      await list;

      list = until(feed.stream, (s) => !_has(s, 'p-andres'));
      actions.add(const AthleteFollowChanged('a-andres', following: false));
      await list;
    });

    test('seguir falla: se revierte y avisa', () async {
      final w = SocialWorld();
      final bloc = w.athlete(), actions = w.actions();
      final ready = until(bloc.stream, (s) => s.status == AthleteStatus.ready);
      bloc.add(const AthleteStarted('a-andres'));
      final followers = (await ready).athlete!.followers;
      w.remote.failSaves = true;
      final up = until(bloc.stream, (s) => s.athlete!.isFollowing);
      final notice = until(actions.stream, (s) => s.noticeId == 1);
      actions.add(const AthleteFollowChanged('a-andres', following: true));
      expect((await up).athlete!.followers, followers + 1);
      expect((await notice).notice, PostNotice.followFailed);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.athlete!.isFollowing, isFalse);
      expect(bloc.state.athlete!.followers, followers);
    });

    test(
      'bloquear quita su contenido en todas partes y cierra su perfil',
      () async {
        final w = SocialWorld();
        final feed = w.feed(), actions = w.actions();
        final athlete = w.athlete(), detail = w.detail();
        await w.open(feed);
        final ready = until(
          athlete.stream,
          (s) => s.status == AthleteStatus.ready,
        );
        athlete.add(const AthleteStarted('a-julian'));
        await ready;
        // Julián comenta en la publicación de Ana.
        final comments = until(detail.stream, (s) => s.comments.isNotEmpty);
        detail.add(const PostDetailStarted('p-manana'));
        await comments;

        final waits = (
          until(
            feed.stream,
            (s) => s.posts.every((p) => p.author.id != 'a-julian'),
          ),
          until(athlete.stream, (s) => s.closed),
          until(detail.stream, (s) => s.comments.isEmpty),
          until(actions.stream, (s) => s.notice == PostNotice.blocked),
        );
        actions.add(const AthleteBlockConfirmed('a-julian'));
        final (_, _, d, _) = await waits.wait;
        expect(d.closed, isFalse);
      },
    );

    test('ocultar y «Deshacer» la devuelven a su sitio', () async {
      final w = SocialWorld();
      final feed = w.feed(), actions = w.actions();
      await w.open(feed);
      final gone = until(feed.stream, (s) => !_has(s, 'p-suave'));
      final notice = until(actions.stream, (s) => s.noticeId == 1);
      actions.add(const PostHidden('p-suave'));
      await gone;
      expect((await notice).postId, 'p-suave');
      final back = until(feed.stream, (s) => _has(s, 'p-suave'));
      actions.add(const PostHideUndone('p-suave'));
      expect((await back).posts[1].id, 'p-suave');
    });

    test(
      'deshacer en el perfil de alguien que no sigo no la mete en mi feed',
      () async {
        final w = SocialWorld();
        final feed = w.feed(), actions = w.actions();
        final theirs = w.athletePosts('a-andres');
        await w.open(feed);
        await w.open(theirs);
        final gone = until(theirs.stream, (s) => s.posts.isEmpty);
        actions.add(const PostHidden('p-andres'));
        await gone;
        final back = until(theirs.stream, (s) => s.posts.isNotEmpty);
        actions.add(const PostHideUndone('p-andres'));
        await back;
        await Future<void>.delayed(Duration.zero);
        expect(_has(feed.state, 'p-andres'), isFalse);
      },
    );

    test('reportar llega al servidor', () async {
      final w = SocialWorld();
      final actions = w.actions();
      final wait = until(actions.stream, (s) => s.noticeId == 1);
      actions.add(const PostReported('p-suave', ReportReason.spam));
      expect((await wait).notice, PostNotice.reported);
      expect(w.remote.reports, [('p-suave', ReportReason.spam)]);
    });

    test('borrar la mía; si falla, vuelve', () async {
      final w = SocialWorld();
      final mine = w.mine(), actions = w.actions();
      final id = (await w.open(mine)).posts.first.id;
      w.remote.failSaves = true;
      var gone = until(mine.stream, (s) => !_has(s, id));
      final back = until(
        mine.stream.skipWhile((s) => _has(s, id)),
        (s) => _has(s, id),
      );
      var notice = until(actions.stream, (s) => s.noticeId == 1);
      actions.add(PostDeleted(id));
      await gone;
      await back;
      expect((await notice).notice, PostNotice.deleteFailed);

      w.remote.failSaves = false;
      gone = until(mine.stream, (s) => !_has(s, id));
      notice = until(actions.stream, (s) => s.noticeId == 2);
      actions.add(PostDeleted(id));
      await gone;
      expect((await notice).notice, PostNotice.deleted);
    });

    test('cambiar quién la ve', () async {
      final w = SocialWorld();
      final mine = w.mine(), actions = w.actions();
      final id = (await w.open(mine)).posts.first.id;
      final wait = until(
        mine.stream,
        (s) => _post(s, id).visibility == ActivityVisibility.onlyMe,
      );
      actions.add(PostVisibilitySaved(id, ActivityVisibility.onlyMe));
      await wait;
    });
  });

  group('descubrir', () {
    test('busca sin tildes, vacío, error y reintento', () async {
      final w = SocialWorld();
      final bloc = w.discover();
      Future<DiscoverState> search(String q) {
        final wait = until(
          bloc.stream,
          (s) => s.query == q && s.status != DiscoverStatus.loading,
        );
        bloc.add(DiscoverQueryChanged(q));
        return wait;
      }

      // El primer estado con la consulta aún trae la lista anterior.
      final started = until(
        bloc.stream,
        (s) => s.status == DiscoverStatus.ready,
      );
      bloc.add(const DiscoverStarted());
      await started;
      var wait = until(
        bloc.stream,
        (s) => s.athletes.length == 1 && s.query == 'sofia',
      );
      bloc.add(const DiscoverQueryChanged('sofia'));
      expect((await wait).athletes.single.name, 'Sofía Duarte');

      wait = until(bloc.stream, (s) => s.query == 'zzz' && s.athletes.isEmpty);
      bloc.add(const DiscoverQueryChanged('zzz'));
      expect((await wait).searching, isTrue);

      wait = until(bloc.stream, (s) => s.status == DiscoverStatus.failure);
      await search('fallar');
      await wait;
    });
  });

  group('publicar', () {
    Future<ComposePostBloc> open(SocialWorld w, {String? sessionId}) async {
      await w.profiles.load('u-laura', name: 'Laura Gómez');
      final bloc = w.compose();
      final wait = until(bloc.stream, (s) => s.status != ComposeStatus.loading);
      bloc.add(ComposePostStarted(PostSource(sessionId: sessionId)));
      await wait;
      return bloc;
    }

    test(
      'texto: errores tras el primer intento y entra en «Mi feed»',
      () async {
        final w = SocialWorld();
        final mine = w.mine();
        await w.open(mine);
        final bloc = await open(w);
        expect(bloc.state.textError, isNull);
        final error = until(bloc.stream, (s) => s.textError != null);
        bloc.add(const ComposePostSubmitted());
        expect((await error).textError, SocialFieldError.empty);

        final sent = until(bloc.stream, (s) => s.status == ComposeStatus.sent);
        final added = until(
          mine.stream,
          (s) => s.posts.first.text == 'Hoy descanso',
        );
        bloc
          ..add(const ComposeTextChanged('Hoy descanso'))
          ..add(const ComposePostSubmitted());
        await sent;
        await added;
      },
    );

    test(
      'si falla, se puede volver a intentar sin perder lo escrito',
      () async {
        final w = SocialWorld();
        final bloc = await open(w);
        w.remote.failSaves = true;
        final failed = until(bloc.stream, (s) => s.failure != null);
        bloc
          ..add(const ComposeTextChanged('Hoy descanso'))
          ..add(const ComposePostSubmitted());
        final s = await failed;
        expect(s.status, ComposeStatus.editing);
        expect(s.failure, const SocialFailure(SocialFailureType.offline));
        expect(s.draft.text, 'Hoy descanso');
      },
    );

    test('elegir foto aún no está disponible', () async {
      final w = SocialWorld();
      final bloc = await open(w);
      final wait = until(bloc.stream, (s) => s.photoFailedId == 1);
      bloc.add(const ComposePhotoRequested());
      await wait;
    });
  });
}
