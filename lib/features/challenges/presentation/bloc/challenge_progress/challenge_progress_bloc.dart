import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../goals/domain/entities/session.dart';
import '../../../../goals/domain/usecases/watch_session_changes.dart';
import '../../../../integrations/domain/entities/synced_activity.dart';
import '../../../../integrations/domain/usecases/watch_new_activities.dart';
import '../../../domain/entities/challenge.dart';
import '../../../domain/entities/challenge_change.dart';
import '../../../domain/usecases/mark_celebrated.dart';
import '../../../domain/usecases/record_activity.dart';
import '../../../domain/usecases/watch_challenges.dart';

part 'challenge_progress_event.dart';
part 'challenge_progress_state.dart';

/// Vive mientras haya sesión. Lleva a los retos cada actividad nueva y cada
/// sesión hecha o deshecha, y decide qué celebrar: una sola vez por reto.
///
/// Si no se puede enviar una actividad no se avisa: el repositorio la deja
/// pendiente y la reintenta.
class ChallengeProgressBloc
    extends Bloc<ChallengeProgressEvent, ChallengeProgressState> {
  ChallengeProgressBloc({
    required this._recordActivity,
    required this._recordSession,
    required this._markCelebrated,
    required WatchNewActivities watchActivities,
    required WatchSessionChanges watchSessions,
    required WatchChallenges watchChallenges,
  }) : super(const ChallengeProgressState()) {
    on<_ActivityArrived>((e, emit) => _recordActivity(e.activity));
    on<_SessionChanged>((e, emit) => _recordSession(e.session));
    on<_ChallengeChanged>(_onChallenge);
    on<ChallengeCelebrationClosed>(_onClosed);
    _subscriptions = [
      watchActivities().listen((a) => add(_ActivityArrived(a))),
      watchSessions().listen((s) => add(_SessionChanged(s))),
      watchChallenges().listen((c) {
        if (c is ChallengeUpdated) add(_ChallengeChanged(c.challenge));
      }),
    ];
  }

  final RecordSyncedActivity _recordActivity;
  final RecordSessionChange _recordSession;
  final MarkCelebrated _markCelebrated;
  late final List<StreamSubscription<Object?>> _subscriptions;

  /// Por celebrar, en orden.
  final List<Challenge> _queue = [];

  /// Los que ya pasaron por aquí, con la fecha en que me uní.
  final Set<(String, DateTime)> _seen = {};

  Future<void> _onChallenge(
    _ChallengeChanged e,
    Emitter<ChallengeProgressState> emit,
  ) async {
    final c = e.challenge;
    if (!c.isReached || c.celebrated) return;
    if (!_seen.add((c.id, c.participation!.joinedAt))) return;
    _queue.add(c);
    if (state.celebrating == null) await _next(emit);
  }

  Future<void> _onClosed(
    ChallengeCelebrationClosed e,
    Emitter<ChallengeProgressState> emit,
  ) => _next(emit);

  /// Se marca como vista al mostrarla: si la app se cierra, no se repite.
  Future<void> _next(Emitter<ChallengeProgressState> emit) async {
    if (_queue.isEmpty) {
      emit(state.copyWith(celebrating: () => null));
      return;
    }
    final c = _queue.removeAt(0);
    emit(state.copyWith(celebrating: () => c));
    await _markCelebrated(c.id);
  }

  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
