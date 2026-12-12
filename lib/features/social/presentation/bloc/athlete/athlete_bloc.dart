import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/athlete.dart';
import '../../../domain/entities/social_change.dart';
import '../../../domain/entities/social_failure.dart';
import '../../../domain/usecases/get_athlete.dart';
import '../../../domain/usecases/watch_social.dart';

part 'athlete_event.dart';
part 'athlete_state.dart';

/// Cabecera del perfil público. Sus publicaciones van en
/// `AthletePostsBloc` y seguir, en `PostActionsBloc`.
class AthleteBloc extends Bloc<AthleteEvent, AthleteState> {
  AthleteBloc({required this._getAthlete, required WatchSocial watchSocial})
    : super(const AthleteState()) {
    on<AthleteStarted>(_onStarted);
    on<_AthleteChanged>((e, emit) {
      switch (e.change) {
        case AthleteChanged(:final athlete) when athlete.id == state.athleteId:
          emit(state.copyWith(athlete: athlete));
        case AthleteBlocked(:final athleteId) when athleteId == state.athleteId:
          emit(state.copyWith(closed: true));
        default:
          break;
      }
    });
    _changes = watchSocial().listen((c) => add(_AthleteChanged(c)));
  }

  final GetAthlete _getAthlete;
  late final StreamSubscription<SocialChange> _changes;

  Future<void> _onStarted(AthleteStarted e, Emitter<AthleteState> emit) async {
    emit(state.copyWith(athleteId: e.athleteId, status: AthleteStatus.loading));
    switch (await _getAthlete(e.athleteId)) {
      case Ok(:final value):
        emit(state.copyWith(status: AthleteStatus.ready, athlete: value));
      case Err(:final failure):
        emit(
          state.copyWith(
            status: failure == const SocialFailure(SocialFailureType.notFound)
                ? AthleteStatus.unavailable
                : AthleteStatus.failure,
          ),
        );
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
