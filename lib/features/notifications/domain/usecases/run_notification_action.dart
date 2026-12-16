import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../clubs/domain/entities/club_member.dart';
import '../../../clubs/domain/usecases/answer_join_request.dart';
import '../../../clubs/domain/usecases/get_club.dart';
import '../../../events/domain/usecases/decline_event_invite.dart';
import '../../../events/domain/usecases/get_event.dart';
import '../../../events/domain/usecases/join_event.dart';
import '../entities/app_notification.dart';
import '../entities/notification_failure.dart';
import '../repositories/notifications_repository.dart';

class NotificationActionParams {
  const NotificationActionParams(this.id, {required this.accept});
  final String id;
  final bool accept;
}

/// «Aceptar» / «Rechazar» dentro de la bandeja (NOT-005). Se ve al instante
/// («Aceptada» o «Rechazada», ya leída) y se revierte si falla. Lo hace el
/// dominio del feature dueño: clubes responde la solicitud y eventos
/// inscribe o rechaza la invitación.
class RunNotificationAction extends UseCase<void, NotificationActionParams> {
  const RunNotificationAction(
    this._repository, {
    required this._getClub,
    required this._answerRequest,
    required this._getEvent,
    required this._joinEvent,
    required this._declineInvite,
  });

  final NotificationsRepository _repository;
  final GetClub _getClub;
  final AnswerJoinRequest _answerRequest;
  final GetEvent _getEvent;
  final JoinEvent _joinEvent;
  final DeclineEventInvite _declineInvite;

  @override
  Future<Result<void>> call(NotificationActionParams params) async {
    final n = _repository.find(params.id);
    final action = n?.action;
    if (n == null || action == null || !n.canAct) {
      return const Err(NotificationFailure(NotificationFailureType.notFound));
    }
    final state = params.accept
        ? NotificationActionState.accepted
        : NotificationActionState.declined;
    _repository.replaceLocal(
      n.copyWith(read: true, action: action.withState(state)),
    );
    final r = await _perform(n, action, params.accept);
    if (r is Err<void>) {
      _repository.replaceLocal(n);
      return const Err(
        NotificationFailure(NotificationFailureType.actionFailed),
      );
    }
    // Si el servidor no se entera, la acción ya quedó hecha en su dueño.
    await _repository.recordAnswer(n.id, state);
    return const Ok(null);
  }

  Future<Result<void>> _perform(
    AppNotification n,
    NotificationAction action,
    bool accept,
  ) async {
    final id = n.target.id;
    switch (action.kind) {
      case NotificationActionKind.clubRequest:
        final requestId = action.requestId;
        final person = n.actor;
        if (requestId == null || person == null) return _missing;
        return switch (await _getClub(id)) {
          Ok(value: final club) => _answerRequest(
            AnswerRequestParams(
              club,
              JoinRequest(
                id: requestId,
                person: PersonRef(
                  id: person.id,
                  name: person.name,
                  photoUrl: person.photoUrl,
                ),
              ),
              accept: accept,
            ),
          ),
          Err(:final failure) => Err(failure),
        };
      case NotificationActionKind.eventInvite:
        if (!accept) return _declineInvite(id);
        return switch (await _getEvent(id)) {
          Ok(value: final event) => _joinEvent(event),
          Err(:final failure) => Err(failure),
        };
    }
  }

  static const _missing = Err<void>(
    NotificationFailure(NotificationFailureType.notFound),
  );
}
