import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../challenges/domain/entities/challenge.dart';
import '../../../../challenges/domain/entities/challenge_change.dart';
import '../../../../challenges/domain/services/challenge_period.dart';
import '../../../../challenges/domain/usecases/get_active_challenges.dart';
import '../../../../challenges/domain/usecases/watch_challenges.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_change.dart';
import '../../../domain/usecases/get_my_clubs.dart';
import '../../../domain/usecases/get_suggested_clubs.dart';
import '../../../domain/usecases/watch_clubs.dart';

part 'my_clubs_event.dart';
part 'my_clubs_state.dart';

/// Mis clubes, los sugeridos y mis retos en curso. Uno solo en el contenedor de
/// Inicio: lo leen Inicio (CLUB-021), Comunidad (CLUB-022) y Mi Perfil.
class MyClubsBloc extends Bloc<MyClubsEvent, MyClubsState> {
  MyClubsBloc({
    required this._getMine,
    required this._getSuggested,
    required this._getChallenges,
    required WatchClubs watchClubs,
    required WatchChallenges watchChallenges,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const MyClubsState()) {
    on<MyClubsStarted>((e, emit) => _load(emit));
    on<MyClubsRefreshed>((e, emit) => _load(emit, refresh: true));
    on<_MyClubsChanged>(_onChanged);
    on<_MyChallengesChanged>(_onChallenge);
    _changes = watchClubs().listen((c) => add(_MyClubsChanged(c)));
    _challengeChanges = watchChallenges().listen(
      (c) => add(_MyChallengesChanged(c)),
    );
  }

  final GetMyClubs _getMine;
  final GetSuggestedClubs _getSuggested;
  final GetActiveChallenges _getChallenges;
  final DateTime Function() _now;
  late final StreamSubscription<ClubChange> _changes;
  late final StreamSubscription<ChallengeChange> _challengeChanges;

  Future<void> _load(Emitter<MyClubsState> emit, {bool refresh = false}) async {
    final keep = refresh && state.status == MyClubsStatus.ready;
    emit(
      keep
          ? state.copyWith(refreshing: true)
          : state.copyWith(status: MyClubsStatus.loading, refreshing: true),
    );
    const none = NoParams();
    final (mine, suggested, challenges) = await (
      _getMine(none),
      _getSuggested(none),
      _getChallenges(none),
    ).wait;
    if (mine case Ok(value: final clubs)) {
      emit(
        MyClubsState(
          status: MyClubsStatus.ready,
          all: clubs,
          allSuggested: switch (suggested) {
            Ok(:final value) => value,
            Err() => state.allSuggested,
          },
          challenges: switch (challenges) {
            Ok(:final value) => value,
            Err() => state.challenges,
          },
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: keep ? MyClubsStatus.ready : MyClubsStatus.failure,
          refreshing: false,
          refreshFailedId: state.refreshFailedId + (keep ? 1 : 0),
        ),
      );
    }
  }

  /// Los clubes de los que salgo se quedan en la lista sin verse: si la
  /// salida falla, vuelven a su sitio.
  void _onChanged(_MyClubsChanged e, Emitter<MyClubsState> emit) {
    switch (e.change) {
      case ClubUpdated(:final club):
        List<Club> put(List<Club> all) => [
          for (final c in all) c.id == club.id ? club : c,
        ];
        final known = state.all.any((c) => c.id == club.id);
        emit(
          state.copyWith(
            all: known || !club.isMember
                ? put(state.all)
                : [...state.all, club],
            allSuggested: put(state.allSuggested),
          ),
        );
      case ClubRemoved(:final clubId):
        emit(
          state.copyWith(
            all: [...state.all.where((c) => c.id != clubId)],
            allSuggested: [...state.allSuggested.where((c) => c.id != clubId)],
          ),
        );
      default:
        break;
    }
  }

  /// Entro a uno, salgo o cambia mi avance.
  void _onChallenge(_MyChallengesChanged e, Emitter<MyClubsState> emit) {
    if (e.change case ChallengeUpdated(challenge: final c)) {
      final active = c.joined && c.phase(_now()) == ChallengePhase.running;
      final known = state.challenges.any((x) => x.id == c.id);
      if (!known && !active) return;
      emit(
        state.copyWith(
          challenges: [
            for (final x in state.challenges)
              if (x.id != c.id) x else if (active) c,
            if (!known) c,
          ],
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    await _challengeChanges.cancel();
    return super.close();
  }
}
