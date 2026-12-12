import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_change.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/usecases/get_active_club_challenge.dart';
import '../../../domain/usecases/get_my_clubs.dart';
import '../../../domain/usecases/get_suggested_clubs.dart';
import '../../../domain/usecases/watch_clubs.dart';

part 'my_clubs_event.dart';
part 'my_clubs_state.dart';

/// Mis clubes, los sugeridos y mi reto activo. Uno solo en el contenedor de
/// Inicio: lo leen Inicio (CLUB-021), Comunidad (CLUB-022) y Mi Perfil.
class MyClubsBloc extends Bloc<MyClubsEvent, MyClubsState> {
  MyClubsBloc({
    required this._getMine,
    required this._getSuggested,
    required this._getChallenge,
    required WatchClubs watchClubs,
  }) : super(const MyClubsState()) {
    on<MyClubsStarted>((e, emit) => _load(emit));
    on<MyClubsRefreshed>((e, emit) => _load(emit, refresh: true));
    on<_MyClubsChanged>(_onChanged);
    _changes = watchClubs().listen((c) => add(_MyClubsChanged(c)));
  }

  final GetMyClubs _getMine;
  final GetSuggestedClubs _getSuggested;
  final GetActiveClubChallenge _getChallenge;
  late final StreamSubscription<ClubChange> _changes;

  Future<void> _load(Emitter<MyClubsState> emit, {bool refresh = false}) async {
    final keep = refresh && state.status == MyClubsStatus.ready;
    emit(
      keep
          ? state.copyWith(refreshing: true)
          : state.copyWith(status: MyClubsStatus.loading, refreshing: true),
    );
    const none = NoParams();
    final (mine, suggested, challenge) = await (
      _getMine(none),
      _getSuggested(none),
      _getChallenge(none),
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
          challenge: switch (challenge) {
            Ok(:final value) => value,
            Err() => state.challenge,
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
      case ClubChallengeChanged(:final challenge):
        final current = state.challenge;
        if (challenge.joined &&
            (current == null || current.id == challenge.id)) {
          emit(state.copyWith(challenge: () => challenge));
        } else if (!challenge.joined && current?.id == challenge.id) {
          emit(state.copyWith(challenge: () => null));
        }
      default:
        break;
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
