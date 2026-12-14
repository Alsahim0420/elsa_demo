import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/social/data/datasources/fake_social_remote_data_source.dart';
import 'package:app_elsa_360/features/social/domain/entities/athlete.dart';
import 'package:app_elsa_360/features/social/domain/entities/social_change.dart';
import 'package:app_elsa_360/features/social/domain/entities/social_failure.dart';
import 'package:app_elsa_360/features/social/domain/entities/social_page.dart';
import 'package:app_elsa_360/features/social/domain/entities/social_post.dart';
import 'package:app_elsa_360/features/social/domain/usecases/block_athlete.dart';
import 'package:app_elsa_360/features/social/domain/usecases/find_athletes.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_athlete_posts.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_feed_page.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_my_social_counts.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_post.dart';
import 'package:app_elsa_360/features/social/domain/usecases/set_following.dart';
import 'package:app_elsa_360/features/social/domain/usecases/toggle_like.dart';
import 'package:app_elsa_360/features/social/domain/validators/social_validators.dart';
import 'package:flutter_test/flutter_test.dart';

import 'social_test_helpers.dart';

const s = AppStringsEs();

Matcher _fails(SocialFailureType type) => isA<Err<Object?>>().having(
  (e) => e.failure,
  'failure',
  SocialFailure(type),
);

void main() {
  group('validadores', () {
    test('título y comentario: obligatorios y con máximo', () {
      expect(SocialValidators.title('  '), SocialFieldError.empty);
      expect(SocialValidators.title('a' * 80), isNull);
      expect(SocialValidators.title('a' * 81), SocialFieldError.tooLong);
      expect(SocialValidators.comment(''), SocialFieldError.empty);
      expect(SocialValidators.comment(' ${'a' * 500} '), isNull);
      expect(SocialValidators.comment('a' * 501), SocialFieldError.tooLong);
    });

    test('texto: opcional solo en una actividad', () {
      expect(SocialValidators.text(''), SocialFieldError.empty);
      expect(SocialValidators.text('', optional: true), isNull);
      expect(
        SocialValidators.text('a' * 501, optional: true),
        SocialFieldError.tooLong,
      );
    });
  });

  test(
    'el feed completo: tres páginas sin repetidas, solo de seguidos',
    () async {
      final w = SocialWorld();
      final get = GetFeedPage(w.repository);
      final ids = <String>[];
      String? cursor;
      var pages = 0;
      do {
        final page = (await get(FeedQuery(cursor: cursor))).ok;
        expect(page.items.length, lessThanOrEqualTo(10));
        expect(page.items.every((p) => p.author.id != 'a-andres'), isTrue);
        ids.addAll(page.items.map((p) => p.id));
        cursor = page.nextCursor;
        pages++;
      } while (cursor != null);
      expect(pages, 3);
      expect(ids, hasLength(26));
      expect(ids.toSet(), hasLength(26));
    },
  );

  test('filtros del feed', () async {
    final w = SocialWorld();
    final get = GetFeedPage(w.repository);
    final run = (await get(const FeedQuery(filter: FeedFilter.running))).ok;
    expect(run.items.every((p) => p.sport == PostSport.running), isTrue);
    final clubs = (await get(const FeedQuery(filter: FeedFilter.clubs))).ok;
    expect(clubs.items.first.id, FakeSocialRemoteDataSource.clubPostId);
    expect(clubs.items.every((p) => p.clubs.isNotEmpty), isTrue);
  });

  test('me gusta: tocar dos veces seguidas deja lo último, también en el '
      'servidor', () async {
    final w = SocialWorld();
    await GetFeedPage(w.repository)(const FeedQuery());
    final like = ToggleLike(w.repository);
    await Future.wait([
      like(const LikeParams('p-suave', liked: true)),
      like(const LikeParams('p-suave', liked: false)),
    ]);
    final p = (await GetPost(w.repository)('p-suave')).ok;
    expect(p.likes, 0);
    expect(p.likedByMe, isFalse);
  });

  test(
    'seguir cambia mis contadores y abre un perfil «solo seguidores»',
    () async {
      final w = SocialWorld();
      const none = NoParams();
      final counts = GetMySocialCounts(w.repository);
      expect((await counts(none)).ok.following, 128);

      final posts = GetAthletePosts(w.repository);
      expect(
        (await posts(const AthletePostsQuery('a-sofia'))).ok.items,
        isEmpty,
      );
      final Athlete sofia = (await FindAthletes(w.repository)('sofia'))
          .ok
          .single;
      expect(sofia.canSeePosts, isFalse);

      final changed = w.repository.changes
          .where((c) => c is CountsChanged)
          .cast<CountsChanged>()
          .first;
      await SetFollowing(w.repository)(
        const FollowParams('a-sofia', following: true),
      );
      expect((await changed).counts.following, 129);
      expect(
        (await posts(const AthletePostsQuery('a-sofia'))).ok.items,
        hasLength(1),
      );
    },
  );

  test(
    'bloquear: sus publicaciones no vuelven en el feed ni en la búsqueda',
    () async {
      final w = SocialWorld();
      final get = GetFeedPage(w.repository);
      await get(const FeedQuery());
      expect(await BlockAthlete(w.repository)('a-ana'), isA<Ok<void>>());
      final page = (await get(const FeedQuery())).ok;
      expect(page.items.any((p) => p.author.id == 'a-ana'), isFalse);
      expect((await FindAthletes(w.repository)('restrepo')).ok, isEmpty);
      expect(
        await GetPost(w.repository)('p-manana'),
        _fails(SocialFailureType.notFound),
      );
    },
  );

  group('compartir una actividad', () {
    test('toma los datos de la sesión y la visibilidad del perfil', () async {
      final w = SocialWorld();
      await w.profiles.load('u-laura', name: 'Laura Gómez');
      final week = (await w.goals.getSessionsBetween(
        testNow.subtract(const Duration(days: 7)),
        testNow.add(const Duration(days: 7)),
      )).ok;
      final done = week.firstWhere((x) => x.status == SessionStatus.done);
      final planned = week.firstWhere((x) => x.status == SessionStatus.planned);

      final draft = (await w.prepare(PostSource(sessionId: done.id))).ok;
      expect(draft.hasTitle, isTrue);
      expect(draft.figures.minutes, done.minutes);
      expect(draft.figures.tss, done.tss);
      expect(draft.visibility, w.profiles.current!.privacy.activities);

      expect(
        await w.prepare(PostSource(sessionId: planned.id)),
        _fails(SocialFailureType.invalid),
      );

      final titled = draft.copyWith(title: '  Rodada  ');
      expect((await w.create(titled)).ok.title, 'Rodada');
      expect(await w.create(titled), _fails(SocialFailureType.alreadyShared));
    });

    test('no se envía nada que no pase los validadores', () async {
      final w = SocialWorld();
      expect(
        await w.create(
          const PostDraft(visibility: ActivityVisibility.everyone),
        ),
        _fails(SocialFailureType.invalid),
      );
    });
  });

  test('textos con datos', () {
    final now = testNow;
    expect(s.socialWhen(now, now), 'ahora');
    expect(
      s.socialWhen(now.subtract(const Duration(hours: 2)), now),
      'hace 2 h',
    );
    expect(s.socialWhen(now.subtract(const Duration(days: 8)), now), '2 dic');
    expect(s.feedPaceValue(312), '5:12 /km');
    expect(s.feedLikes(1, liked: true), '1 me gusta, te gusta');
    expect(s.feedComments(2), '2 comentarios');
  });
}
