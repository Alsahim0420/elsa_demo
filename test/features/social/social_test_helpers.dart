import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_session.dart';
import 'package:app_elsa_360/features/profile/data/datasources/fake_profile_remote_data_source.dart';
import 'package:app_elsa_360/features/profile/data/datasources/profile_photo_source.dart';
import 'package:app_elsa_360/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/get_profile.dart';
import 'package:app_elsa_360/features/social/data/datasources/fake_social_remote_data_source.dart';
import 'package:app_elsa_360/features/social/data/datasources/post_photo_source.dart';
import 'package:app_elsa_360/features/social/data/repositories/social_repository_impl.dart';
import 'package:app_elsa_360/features/social/domain/entities/social_post.dart';
import 'package:app_elsa_360/features/social/domain/usecases/add_comment.dart';
import 'package:app_elsa_360/features/social/domain/usecases/block_athlete.dart';
import 'package:app_elsa_360/features/social/domain/usecases/change_post_visibility.dart';
import 'package:app_elsa_360/features/social/domain/usecases/create_post.dart';
import 'package:app_elsa_360/features/social/domain/usecases/delete_comment.dart';
import 'package:app_elsa_360/features/social/domain/usecases/delete_post.dart';
import 'package:app_elsa_360/features/social/domain/usecases/find_athletes.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_athlete.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_athlete_posts.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_comments.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_feed_page.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_my_posts.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_post.dart';
import 'package:app_elsa_360/features/social/domain/usecases/pick_post_photo.dart';
import 'package:app_elsa_360/features/social/domain/usecases/prepare_post.dart';
import 'package:app_elsa_360/features/social/domain/usecases/report_post.dart';
import 'package:app_elsa_360/features/social/domain/usecases/set_following.dart';
import 'package:app_elsa_360/features/social/domain/usecases/set_post_hidden.dart';
import 'package:app_elsa_360/features/social/domain/usecases/toggle_like.dart';
import 'package:app_elsa_360/features/social/domain/usecases/watch_social.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/athlete/athlete_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/compose_post/compose_post_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/discover/discover_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/post_actions/post_actions_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:app_elsa_360/features/social/presentation/bloc/post_list/post_list_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../goals/goals_test_helpers.dart';

export '../goals/goals_test_helpers.dart' show testNow, until;

extension Value<T> on Result<T> {
  T get ok => (this as Ok<T>).value;
}

/// Repositorios reales con fuentes simuladas sin latencia.
class SocialWorld {
  SocialWorld({bool followsNobody = false, Duration latency = Duration.zero})
    : remote = FakeSocialRemoteDataSource(
        latency: latency,
        followsNobody: followsNobody,
        now: () => testNow,
      );

  final FakeSocialRemoteDataSource remote;

  late final repository = SocialRepositoryImpl(
    remote: remote,
    photos: const UnavailablePostPhotoSource(),
    viewer: () => const PostAuthor(id: 'u-laura', name: 'Laura Gómez'),
  );
  late final profiles = ProfileRepositoryImpl(
    remote: FakeProfileRemoteDataSource(latency: Duration.zero),
    photos: FakeProfilePhotoSource(latency: Duration.zero),
  );
  late final goals = GoalsRepositoryImpl(
    remote: FakeGoalsRemoteDataSource(
      latency: Duration.zero,
      now: () => testNow,
    ),
    gpxFiles: FakeGpxFileSource(),
    athlete: StubAthlete(),
  );

  late final watch = WatchSocial(repository);
  late final prepare = PreparePost(GetSession(goals), GetProfile(profiles));
  late final create = CreatePost(repository);

  T _closing<T extends dynamic>(T bloc) {
    addTearDown(() => (bloc as dynamic).close());
    return bloc;
  }

  SocialFeedBloc feed() => _closing(
    SocialFeedBloc(getFeed: GetFeedPage(repository), watchSocial: watch),
  );
  MyFeedBloc mine() => _closing(
    MyFeedBloc(getMyPosts: GetMyPosts(repository), watchSocial: watch),
  );
  AthletePostsBloc athletePosts(String id) => _closing(
    AthletePostsBloc(
      athleteId: id,
      getPosts: GetAthletePosts(repository),
      watchSocial: watch,
    ),
  );
  AthleteBloc athlete() => _closing(
    AthleteBloc(getAthlete: GetAthlete(repository), watchSocial: watch),
  );
  DiscoverBloc discover() => _closing(
    DiscoverBloc(
      find: FindAthletes(repository),
      watchSocial: watch,
      debounce: Duration.zero,
    ),
  );
  PostDetailBloc detail() => _closing(
    PostDetailBloc(
      getPost: GetPost(repository),
      getComments: GetComments(repository),
      addComment: AddComment(repository),
      deleteComment: DeleteComment(repository),
      watchSocial: watch,
      now: () => testNow,
    ),
  );
  PostActionsBloc actions() => _closing(
    PostActionsBloc(
      toggleLike: ToggleLike(repository),
      setHidden: SetPostHidden(repository),
      deletePost: DeletePost(repository),
      changeVisibility: ChangePostVisibility(repository),
      setFollowing: SetFollowing(repository),
      report: ReportPost(repository),
      block: BlockAthlete(repository),
    ),
  );
  ComposePostBloc compose() => _closing(
    ComposePostBloc(
      prepare: prepare,
      create: create,
      pickPhoto: PickPostPhoto(repository),
    ),
  );

  /// Abre [bloc] y espera la primera carga.
  Future<PostListState> open(PostListBloc bloc) {
    final wait = until(
      bloc.stream,
      (s) => s.status != PostListStatus.loading && !s.refreshing,
    );
    bloc.add(const PostListStarted());
    return wait;
  }

  Future<PostListState> more(PostListBloc bloc) {
    final wait = until(
      bloc.stream.skip(1),
      (s) => s.moreStatus != MoreStatus.loading,
    );
    bloc.add(const PostListMoreRequested());
    return wait;
  }
}
