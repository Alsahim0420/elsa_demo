import 'package:app_elsa_360/core/domain/person_ref.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/challenges_local_data_source.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/fake_challenges_remote_data_source.dart';
import 'package:app_elsa_360/features/challenges/data/repositories/challenges_repository_impl.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/get_active_challenges.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/get_club_challenges.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/watch_challenges.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/club_media_source.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import 'package:app_elsa_360/features/clubs/data/repositories/clubs_repository_impl.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club_change.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/answer_join_request.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/cancel_join_request.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/change_member_role.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/create_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/delete_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_club_highlights.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_club_members.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_club_messages.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_join_requests.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_my_clubs.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_suggested_clubs.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/invite_to_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/join_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/leave_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/pick_club_logo.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/pick_club_media.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/publish_club_highlight.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/remove_club_member.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/search_clubs.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/send_club_message.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/update_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/watch_clubs.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_actions/club_actions_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_chat/club_chat_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_content_form/club_content_form_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_detail/club_detail_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_form/club_form_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_members/club_members_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_search/club_search_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/my_clubs/my_clubs_bloc.dart';
import 'package:app_elsa_360/features/events/data/datasources/events_local_data_source.dart';
import 'package:app_elsa_360/features/events/data/datasources/fake_events_remote_data_source.dart';
import 'package:app_elsa_360/features/events/data/repositories/events_repository_impl.dart';
import 'package:app_elsa_360/features/events/domain/usecases/get_club_events.dart';
import 'package:app_elsa_360/features/events/domain/usecases/watch_events.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_subscription_tier.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/start_premium.dart';
import 'package:flutter_test/flutter_test.dart';

import '../goals/goals_test_helpers.dart';

export '../goals/goals_test_helpers.dart' show testNow, until;

typedef ClubsFake = FakeClubsRemoteDataSource;

extension Value<T> on Result<T> {
  T get ok => (this as Ok<T>).value;
}

/// Repositorios reales con fuentes simuladas sin latencia.
class ClubsWorld {
  ClubsWorld({this.emptyWorld = false, FakeGoalsRemoteDataSource? goalsRemote})
    : goalsRemote =
          goalsRemote ??
          FakeGoalsRemoteDataSource(latency: Duration.zero, now: () => testNow),
      remote = FakeClubsRemoteDataSource(
        latency: Duration.zero,
        emptyWorld: emptyWorld,
        now: () => testNow,
      ) {
    final sub = repository.changes.listen(changes.add);
    addTearDown(sub.cancel);
  }

  final bool emptyWorld;
  final FakeGoalsRemoteDataSource goalsRemote;
  final FakeClubsRemoteDataSource remote;
  final List<ClubChange> changes = [];
  PersonRef? viewer = const PersonRef(id: 'u-laura', name: 'Laura Gómez');

  late final repository = ClubsRepositoryImpl(
    remote: remote,
    media: const UnavailableClubMediaSource(),
    viewer: () => viewer,
  );

  /// Los retos comparten los clubes de la persona, como en la app.
  late final challengesRemote = FakeChallengesRemoteDataSource(
    latency: Duration.zero,
    emptyWorld: emptyWorld,
    myClubs: () => remote.memberIds,
    now: () => testNow,
  );
  final challengesLocal = InMemoryChallengesLocalDataSource();
  late final challenges = newChallenges();

  /// Otro repositorio con lo mismo guardado: como reabrir la app.
  ChallengesRepositoryImpl newChallenges() => ChallengesRepositoryImpl(
    remote: challengesRemote,
    local: challengesLocal,
    viewer: () => viewer,
    now: () => testNow,
  );
  late final watchChallenges = WatchChallenges(challenges);

  /// Los eventos del club son los de «12 · Eventos», como en la app.
  late final eventsRemote = FakeEventsRemoteDataSource(
    latency: Duration.zero,
    emptyWorld: emptyWorld,
    adminClubs: () => remote.adminIds,
    now: () => testNow,
  );
  late final events = EventsRepositoryImpl(
    remote: eventsRemote,
    local: InMemoryEventsLocalDataSource(),
    viewer: () => viewer,
    now: () => testNow,
  );
  late final watchEvents = WatchEvents(events);

  late final goals = GoalsRepositoryImpl(
    remote: goalsRemote,
    gpxFiles: FakeGpxFileSource(),
    athlete: StubAthlete(),
  );
  late final watch = WatchClubs(repository);
  late final join = JoinClub(repository, GetSubscriptionTier(goals));

  /// Deja que los cambios ya publicados lleguen a quien escucha.
  static Future<void> flush() => Future<void>.delayed(Duration.zero);

  Future<Club> club(String id) async {
    final c = (await repository.getClub(id)).ok;
    await flush();
    return c;
  }

  T _closing<T extends dynamic>(T bloc) {
    addTearDown(() => (bloc as dynamic).close());
    return bloc;
  }

  MyClubsBloc mine() => _closing(
    MyClubsBloc(
      getMine: GetMyClubs(repository),
      getSuggested: GetSuggestedClubs(repository),
      getChallenges: GetActiveChallenges(challenges),
      watchClubs: watch,
      watchChallenges: watchChallenges,
      now: () => testNow,
    ),
  );
  ClubSearchBloc search() => _closing(
    ClubSearchBloc(
      search: SearchClubs(repository),
      watchClubs: watch,
      debounce: Duration.zero,
    ),
  );
  ClubDetailBloc detail() => _closing(
    ClubDetailBloc(
      getClub: GetClub(repository),
      getEvents: GetClubEvents(events),
      getChallenges: GetClubChallenges(challenges),
      getHighlights: GetClubHighlights(repository),
      getRequests: GetJoinRequests(repository),
      watchClubs: watch,
      watchChallenges: watchChallenges,
      watchEvents: watchEvents,
    ),
  );
  ClubMembersBloc members() => _closing(
    ClubMembersBloc(
      getClub: GetClub(repository),
      getMembers: GetClubMembers(repository),
      watch: watch,
      debounce: Duration.zero,
    ),
  );
  ClubActionsBloc actions() => _closing(
    ClubActionsBloc(
      join: join,
      cancelRequest: CancelJoinRequest(repository),
      leave: LeaveClub(repository),
      delete: DeleteClub(repository),
      changeRole: ChangeMemberRole(repository),
      removeMember: RemoveClubMember(repository),
      answerRequest: AnswerJoinRequest(repository),
      invite: InviteToClub(repository),
      startPremium: StartPremium(goals),
    ),
  );
  ClubFormBloc form() => _closing(
    ClubFormBloc(
      getClub: GetClub(repository),
      create: CreateClub(repository),
      update: UpdateClub(repository),
      pickLogo: PickClubLogo(repository),
    ),
  );
  ClubContentFormBloc contentForm() => _closing(
    ClubContentFormBloc(
      getClub: GetClub(repository),
      publish: PublishClubHighlight(repository),
      pickMedia: PickClubMedia(repository),
    ),
  );
  ClubChatBloc chat() => _closing(
    ClubChatBloc(
      getMessages: GetClubMessages(repository),
      send: SendClubMessage(repository),
      watch: watch,
      now: () => testNow,
    ),
  );

  Future<MyClubsState> openMine(MyClubsBloc bloc) {
    final wait = until(bloc.stream, (s) => s.status != MyClubsStatus.loading);
    bloc.add(const MyClubsStarted());
    return wait;
  }

  /// Abre el club y espera su primera sección (si se puede ver).
  Future<ClubDetailState> openDetail(
    ClubDetailBloc bloc,
    String id, {
    ClubSection section = ClubSection.events,
  }) {
    final wait = until(
      bloc.stream,
      (s) => switch (s.status) {
        ClubDetailStatus.loading => false,
        ClubDetailStatus.ready =>
          (s.club!.isPrivate && !s.club!.isMember) ||
              const {
                ClubSectionStatus.ready,
                ClubSectionStatus.failure,
              }.contains(s.statusOf(section)),
        _ => true,
      },
    );
    bloc.add(ClubDetailStarted(id, section: section));
    return wait;
  }

  /// Pide una acción y espera su aviso.
  Future<ClubActionsState> act(
    ClubActionsBloc bloc,
    ClubActionsEvent event,
  ) async {
    final wait = bloc.stream.first;
    bloc.add(event);
    final state = await wait;
    await flush();
    return state;
  }
}
