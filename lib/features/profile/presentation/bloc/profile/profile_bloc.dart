import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../challenges/domain/entities/challenge.dart';
import '../../../../challenges/domain/entities/challenge_change.dart';
import '../../../../challenges/domain/services/challenge_period.dart';
import '../../../../challenges/domain/usecases/get_my_challenges.dart';
import '../../../../challenges/domain/usecases/watch_challenges.dart';
import '../../../../goals/domain/entities/goal.dart';
import '../../../../integrations/domain/entities/integration_connection.dart';
import '../../../../integrations/domain/entities/integration_provider.dart';
import '../../../../integrations/domain/usecases/get_connections.dart';
import '../../../../integrations/domain/usecases/watch_connections.dart';
import '../../../../social/domain/entities/athlete.dart';
import '../../../../social/domain/entities/social_change.dart';
import '../../../../social/domain/usecases/get_my_social_counts.dart';
import '../../../../social/domain/usecases/watch_social.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/entities/profile_summary.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/get_profile_summary.dart';
import '../../../domain/usecases/watch_profile.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// Mi Perfil (PER-004/005) y el nombre de la persona en Inicio: el perfil
/// (se actualiza solo cuando cambia), el resumen del periodo y deporte
/// elegidos, el estado de Strava y los contadores de seguidos y seguidores
/// (de `social`, para que cambien al seguir a alguien) y mis retos (de
/// `challenges`, para que cambien al unirme o salir).
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required this._getProfile,
    required this._getSummary,
    required this._getConnections,
    required this._getCounts,
    required this._getChallenges,
    required WatchProfile watchProfile,
    required WatchConnections watchConnections,
    required WatchSocial watchSocial,
    required WatchChallenges watchChallenges,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ProfileState()) {
    on<ProfileStarted>(_onStarted);
    on<ProfileRetried>(_onStarted);
    on<ProfilePeriodChanged>(
      (e, emit) => _loadSummary(emit, state.copyWith(period: e.period)),
    );
    on<ProfileSportChanged>(
      (e, emit) => _loadSummary(emit, state.copyWith(sport: e.sport)),
    );
    on<_ProfileChanged>(
      (e, emit) =>
          emit(state.copyWith(profile: e.profile, status: ProfileStatus.ready)),
    );
    on<_ProfileConnectionsChanged>(
      (e, emit) => emit(state.copyWith(strava: () => _strava(e.connections))),
    );
    on<_ProfileCountsChanged>(
      (e, emit) => emit(state.copyWith(counts: e.counts)),
    );
    on<_ProfileChallengeChanged>((e, emit) {
      final all = state.challenges;
      // Sin cargar, ya llegará con la lista.
      if (all == null) return;
      emit(
        state.copyWith(
          challenges: [
            ...all.where((c) => c.id != e.challenge.id),
            if (e.challenge.joined) e.challenge,
          ],
        ),
      );
    });
    _challengeChanges = watchChallenges().listen((c) {
      if (c is ChallengeUpdated) add(_ProfileChallengeChanged(c.challenge));
    });
    _profileChanges = watchProfile().listen((p) => add(_ProfileChanged(p)));
    _connectionChanges = watchConnections().listen(
      (c) => add(_ProfileConnectionsChanged(c)),
    );
    _socialChanges = watchSocial().listen((c) {
      if (c is CountsChanged) add(_ProfileCountsChanged(c.counts));
    });
  }

  final GetProfile _getProfile;
  final GetProfileSummary _getSummary;
  final GetConnections _getConnections;
  final GetMySocialCounts _getCounts;
  final GetMyChallenges _getChallenges;
  final DateTime Function() _now;
  late final StreamSubscription<Profile> _profileChanges;
  late final StreamSubscription<List<IntegrationConnection>> _connectionChanges;
  late final StreamSubscription<SocialChange> _socialChanges;
  late final StreamSubscription<ChallengeChange> _challengeChanges;

  /// Para «Sincronizado hace 2 h» y el aviso de 90 días.
  DateTime now() => _now();

  static IntegrationConnection? _strava(List<IntegrationConnection> all) =>
      all.where((c) => c.provider == IntegrationProvider.strava).firstOrNull;

  Future<void> _onStarted(ProfileEvent e, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    final (profile, connections) = await (
      _getProfile(const NoParams()),
      _getConnections(const NoParams()),
    ).wait;
    if (connections case Ok(:final value)) {
      emit(state.copyWith(strava: () => _strava(value)));
    }
    switch (profile) {
      case Ok(:final value):
        emit(state.copyWith(status: ProfileStatus.ready, profile: value));
        await Future.wait([
          _loadSummary(emit, state),
          _loadCounts(emit),
          _loadChallenges(emit),
        ]);
      case Err():
        emit(state.copyWith(status: ProfileStatus.failure));
    }
  }

  Future<void> _loadCounts(Emitter<ProfileState> emit) async {
    if (await _getCounts(const NoParams()) case Ok(:final value)) {
      emit(state.copyWith(counts: value));
    }
  }

  Future<void> _loadChallenges(Emitter<ProfileState> emit) async {
    if (await _getChallenges(const NoParams()) case Ok(:final value)) {
      emit(state.copyWith(challenges: value));
    }
  }

  Future<void> _loadSummary(
    Emitter<ProfileState> emit,
    ProfileState next,
  ) async {
    emit(next.copyWith(summaryStatus: ProfileStatus.loading));
    final result = await _getSummary(
      SummaryQuery(period: next.period, sport: next.sport),
    );
    // Si mientras tanto cambió el filtro, gana la última petición.
    if (state.period != next.period || state.sport != next.sport) return;
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(summaryStatus: ProfileStatus.ready, summary: value),
        );
      case Err():
        emit(state.copyWith(summaryStatus: ProfileStatus.failure));
    }
  }

  @override
  Future<void> close() async {
    await _profileChanges.cancel();
    await _connectionChanges.cancel();
    await _socialChanges.cancel();
    await _challengeChanges.cancel();
    return super.close();
  }
}
