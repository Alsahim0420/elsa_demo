import 'package:app_elsa_360/core/domain/person_ref.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/challenges_local_data_source.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/fake_challenges_remote_data_source.dart';
import 'package:app_elsa_360/features/challenges/data/repositories/challenges_repository_impl.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/club_media_source.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import 'package:app_elsa_360/features/clubs/data/repositories/clubs_repository_impl.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_club.dart';
import 'package:app_elsa_360/features/events/data/datasources/events_local_data_source.dart';
import 'package:app_elsa_360/features/events/data/datasources/fake_events_remote_data_source.dart';
import 'package:app_elsa_360/features/events/data/datasources/unavailable_event_device.dart';
import 'package:app_elsa_360/features/events/data/repositories/events_repository_impl.dart';
import 'package:app_elsa_360/features/events/domain/entities/event.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_change.dart';
import 'package:app_elsa_360/features/events/domain/usecases/cancel_event.dart';
import 'package:app_elsa_360/features/events/domain/usecases/device_actions.dart';
import 'package:app_elsa_360/features/events/domain/usecases/get_event.dart';
import 'package:app_elsa_360/features/events/domain/usecases/get_event_viewer.dart';
import 'package:app_elsa_360/features/events/domain/usecases/get_events.dart';
import 'package:app_elsa_360/features/events/domain/usecases/get_participants.dart';
import 'package:app_elsa_360/features/events/domain/usecases/join_event.dart';
import 'package:app_elsa_360/features/events/domain/usecases/leave_event.dart';
import 'package:app_elsa_360/features/events/domain/usecases/manage_event.dart';
import 'package:app_elsa_360/features/events/domain/usecases/pay_event.dart';
import 'package:app_elsa_360/features/events/domain/usecases/record_event_activity.dart';
import 'package:app_elsa_360/features/events/domain/usecases/save_event.dart';
import 'package:app_elsa_360/features/events/domain/usecases/set_event_attendance.dart';
import 'package:app_elsa_360/features/events/domain/usecases/tickets.dart';
import 'package:app_elsa_360/features/events/domain/usecases/watch_events.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/event_actions/event_actions_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/event_check_in/event_check_in_bloc.dart';
import 'package:app_elsa_360/features/events/domain/usecases/invite_to_event.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/event_detail/event_detail_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/event_form/event_form_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/events/events_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/tickets/tickets_bloc.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/social/data/datasources/fake_social_remote_data_source.dart';
import 'package:app_elsa_360/features/social/data/datasources/post_photo_source.dart';
import 'package:app_elsa_360/features/social/data/repositories/social_repository_impl.dart';
import 'package:app_elsa_360/features/social/domain/usecases/find_athletes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../billing/billing_test_helpers.dart';
import '../goals/goals_test_helpers.dart';

export '../goals/goals_test_helpers.dart' show testNow, until;

typedef EventsFake = FakeEventsRemoteDataSource;

extension EventValue<T> on Result<T> {
  T get ok => (this as Ok<T>).value;
}

/// Repositorios reales con fuentes simuladas sin latencia y el reloj fijo
/// de las pruebas ([testNow]).
class EventsWorld {
  EventsWorld({bool emptyWorld = false})
    : clubsRemote = FakeClubsRemoteDataSource(
        latency: Duration.zero,
        now: () => testNow,
      ) {
    remote = FakeEventsRemoteDataSource(
      latency: Duration.zero,
      emptyWorld: emptyWorld,
      adminClubs: () => clubsRemote.adminIds,
      now: () => testNow,
    );
    final sub = repository.changes.listen(changes.add);
    addTearDown(sub.cancel);
  }

  final FakeClubsRemoteDataSource clubsRemote;
  late final FakeEventsRemoteDataSource remote;
  final local = InMemoryEventsLocalDataSource();
  final List<EventChange> changes = [];
  PersonRef? viewer = const PersonRef(id: 'u-laura', name: 'Laura Gómez');

  /// Datos de la persona (los pide un evento oficial).
  Profile? profile;

  late final repository = newRepository();

  /// Otro repositorio con lo mismo guardado: como reabrir la app.
  EventsRepositoryImpl newRepository() => EventsRepositoryImpl(
    remote: remote,
    local: local,
    viewer: () => viewer,
    now: () => testNow,
  );

  late final goals = GoalsRepositoryImpl(
    remote: FakeGoalsRemoteDataSource(
      latency: Duration.zero,
      now: () => testNow,
    ),
    gpxFiles: FakeGpxFileSource(),
    athlete: StubAthlete(),
  );

  /// Freemium; `billing.setPro(true)` simula la compra.
  final billing = StubBilling();
  late final tier = billing.has;

  late final challengesRemote = FakeChallengesRemoteDataSource(
    latency: Duration.zero,
    now: () => testNow,
  );
  late final challenges = ChallengesRepositoryImpl(
    remote: challengesRemote,
    local: InMemoryChallengesLocalDataSource(),
    viewer: () => viewer,
    now: () => testNow,
  );

  late final clubs = ClubsRepositoryImpl(
    remote: clubsRemote,
    media: const UnavailableClubMediaSource(),
    viewer: () => viewer,
  );
  late final social = SocialRepositoryImpl(
    remote: FakeSocialRemoteDataSource(
      latency: Duration.zero,
      now: () => testNow,
    ),
    photos: const UnavailablePostPhotoSource(),
    viewer: () => viewer,
  );

  late final watch = WatchEvents(repository);
  late final join = JoinEvent(repository, () => profile, now: () => testNow);
  late final save = SaveEvent(repository, tier, now: () => testNow);
  late final record = RecordEventActivity(
    repository,
    challenges,
    now: () => testNow,
  );
  static const device = UnavailableEventDevice();

  /// Deja que los cambios ya publicados lleguen a quien escucha.
  static Future<void> flush() => Future<void>.delayed(Duration.zero);

  Future<Event> event(String id) async {
    final e = (await repository.getEvent(id)).ok;
    await flush();
    return e;
  }

  T _closing<T extends dynamic>(T bloc) {
    addTearDown(() => (bloc as dynamic).close());
    return bloc;
  }

  EventsBloc list() => _closing(
    EventsBloc(
      getEvents: GetEvents(repository),
      watchEvents: watch,
      now: () => testNow,
    ),
  );

  EventDetailBloc detail() => _closing(
    EventDetailBloc(
      getEvent: GetEvent(repository),
      getViewer: GetEventViewer(repository, tier),
      getParticipants: GetParticipants(repository),
      watchEvents: watch,
    ),
  );

  EventActionsBloc actions() => _closing(
    EventActionsBloc(
      join: join,
      leave: LeaveEvent(repository, now: () => testNow),
      attendance: SetEventAttendance(repository, now: () => testNow),
      pay: PayEvent(repository, () => profile, now: () => testNow),
      cancel: CancelEvent(repository, now: () => testNow),
      register: RegisterAttendee(repository),
      remove: RemoveAttendee(repository),
      record: record,
      maps: const OpenEventInMaps(device),
      calendar: const ExportEventToCalendar(device),
      reminder: const ScheduleEventReminder(device),
      link: const OpenEventLink(device),
      share: const ShareEventOutside(device),
    ),
  );

  EventFormBloc form() => _closing(
    EventFormBloc(
      getEvent: GetEvent(repository),
      getClub: GetClub(clubs),
      getViewer: GetEventViewer(repository, tier),
      save: save,
      invite: InviteToEvent(repository),
      findAthletes: FindAthletes(social),
      pickLogo: const PickSponsorLogo(device),
      now: () => testNow,
    ),
  );

  EventCheckInBloc door() => _closing(
    EventCheckInBloc(
      getEvents: GetEvents(repository),
      getViewer: GetEventViewer(repository, tier),
      getDoor: GetDoor(repository),
      checkIn: CheckIn(repository),
      scan: const ScanTicket(device),
      now: () => testNow,
    ),
  );

  TicketsBloc tickets() => _closing(
    TicketsBloc(
      getTickets: GetTickets(repository),
      watchEvents: watch,
      now: () => testNow,
    ),
  );

  /// Lanza [event] en [bloc] y espera el aviso que produce.
  Future<EventActionsState> act(EventActionsBloc bloc, Object event) {
    final before = bloc.state.noticeId;
    final done = until(bloc.stream, (s) => s.noticeId > before);
    bloc.add(event as EventActionsEvent);
    return done;
  }
}
