import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../integrations/domain/entities/integration_connection.dart';
import '../../../../integrations/domain/entities/integration_provider.dart';
import '../../../../integrations/domain/usecases/get_connections.dart';
import '../../../../integrations/domain/usecases/watch_connections.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/entities/profile_summary.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/get_profile_summary.dart';
import '../../../domain/usecases/watch_profile.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// Mi Perfil (PER-004/005) y el nombre de la persona en Inicio: el perfil
/// (se actualiza solo cuando cambia), el resumen del periodo y deporte
/// elegidos y el estado de Strava.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required this._getProfile,
    required this._getSummary,
    required this._getConnections,
    required WatchProfile watchProfile,
    required WatchConnections watchConnections,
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
    _profileChanges = watchProfile().listen((p) => add(_ProfileChanged(p)));
    _connectionChanges = watchConnections().listen(
      (c) => add(_ProfileConnectionsChanged(c)),
    );
  }

  final GetProfile _getProfile;
  final GetProfileSummary _getSummary;
  final GetConnections _getConnections;
  final DateTime Function() _now;
  late final StreamSubscription<Profile> _profileChanges;
  late final StreamSubscription<List<IntegrationConnection>> _connectionChanges;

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
        await _loadSummary(emit, state);
      case Err():
        emit(state.copyWith(status: ProfileStatus.failure));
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
    return super.close();
  }
}
