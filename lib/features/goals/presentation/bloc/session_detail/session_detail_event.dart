part of 'session_detail_bloc.dart';

sealed class SessionDetailEvent {
  const SessionDetailEvent();
}

/// Carga la sesión y la suscripción (también «Reintentar»).
final class SessionDetailStarted extends SessionDetailEvent {
  const SessionDetailStarted(this.sessionId);
  final String sessionId;
}

/// «Indoor» / «Outdoor».
final class SessionModeChanged extends SessionDetailEvent {
  const SessionModeChanged(this.mode);
  final SessionMode mode;
}

/// «Marcar como hecha».
final class SessionMarkDonePressed extends SessionDetailEvent {
  const SessionMarkDonePressed();
}

/// «Omitir sesión» (propuesto).
final class SessionSkipPressed extends SessionDetailEvent {
  const SessionSkipPressed();
}

/// «Deshacer · 72h».
final class SessionUndoPressed extends SessionDetailEvent {
  const SessionUndoPressed();
}

/// «Mover sesión» al día elegido.
final class SessionRescheduleSubmitted extends SessionDetailEvent {
  const SessionRescheduleSubmitted(this.date);
  final DateTime? date;
}

/// «Enviar al dispositivo».
final class SessionSendPressed extends SessionDetailEvent {
  const SessionSendPressed();
}

/// Cambiaron los derechos (se compró Pro, terminó la prueba…).
final class _EntitlementsChanged extends SessionDetailEvent {
  const _EntitlementsChanged(this.entitlements);
  final Entitlements entitlements;
}
