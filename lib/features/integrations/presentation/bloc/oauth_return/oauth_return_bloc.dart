import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/integration_failure.dart';
import '../../../domain/entities/integration_provider.dart';
import '../../../domain/usecases/connect_integration.dart';
import '../../../domain/usecases/sync_integration.dart';

part 'oauth_return_event.dart';
part 'oauth_return_state.dart';

/// Vuelta de OAuth (ACT-004): con éxito trae las actividades; con error
/// deja reintentar la autorización.
class OAuthReturnBloc extends Bloc<OAuthReturnEvent, OAuthReturnState> {
  OAuthReturnBloc({
    required this._connect,
    required this._sync,
    required IntegrationProvider provider,
    bool linkedElsewhere = false,
  }) : super(
         OAuthReturnState(
           provider: provider,
           linkedElsewhere: linkedElsewhere,
           status: linkedElsewhere
               ? OAuthReturnStatus.error
               : OAuthReturnStatus.syncing,
         ),
       ) {
    on<OAuthReturnStarted>(_onStarted);
    on<OAuthReturnRetried>(_onRetried);
  }

  final ConnectIntegration _connect;
  final SyncIntegration _sync;

  Future<void> _onStarted(
    OAuthReturnStarted e,
    Emitter<OAuthReturnState> emit,
  ) async {
    if (state.status == OAuthReturnStatus.syncing) await _syncNow(emit);
  }

  Future<void> _syncNow(Emitter<OAuthReturnState> emit) async {
    switch (await _sync(state.provider)) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: OAuthReturnStatus.synced,
            completedSessions: value.completedSessionIds.length,
          ),
        );
      case Err():
        emit(state.copyWith(status: OAuthReturnStatus.syncFailed));
    }
  }

  Future<void> _onRetried(
    OAuthReturnRetried e,
    Emitter<OAuthReturnState> emit,
  ) async {
    if (state.status != OAuthReturnStatus.error) return;
    emit(state.copyWith(status: OAuthReturnStatus.retrying));
    switch (await _connect(state.provider)) {
      case Ok():
        emit(state.copyWith(status: OAuthReturnStatus.syncing));
        await _syncNow(emit);
      case Err(:final failure):
        emit(
          state.copyWith(
            status: OAuthReturnStatus.error,
            linkedElsewhere:
                failure is IntegrationFailure &&
                failure.type == IntegrationFailureType.accountLinkedElsewhere,
          ),
        );
    }
  }
}
