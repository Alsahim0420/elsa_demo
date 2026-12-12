part of 'coach_chat_bloc.dart';

sealed class CoachChatEvent {
  const CoachChatEvent();
}

/// Abre la conversación con [agentId] desde [origin] (con la sesión abierta
/// si viene de `/sesion`).
final class CoachChatStarted extends CoachChatEvent {
  const CoachChatStarted(
    this.agentId, {
    this.origin = CoachOrigin.tab,
    this.sessionId,
  });
  final String agentId;
  final CoachOrigin origin;
  final String? sessionId;
}

/// «Reintentar» tras un fallo de carga.
final class CoachChatReloaded extends CoachChatEvent {
  const CoachChatReloaded();
}

final class CoachStyleSelected extends CoachChatEvent {
  const CoachStyleSelected(this.style);
  final CoachStyle style;
}

final class CoachStyleConfirmed extends CoachChatEvent {
  const CoachStyleConfirmed();
}

/// «Cambiar estilo» del menú ⋯ (propuesto).
final class CoachStyleChangeRequested extends CoachChatEvent {
  const CoachStyleChangeRequested();
}

final class CoachMessageSent extends CoachChatEvent {
  const CoachMessageSent(this.text);
  final String text;
}

final class CoachSuggestionTapped extends CoachChatEvent {
  const CoachSuggestionTapped(this.text);
  final String text;
}

/// «Reenviar» el mensaje que no se pudo enviar.
final class CoachRetryRequested extends CoachChatEvent {
  const CoachRetryRequested();
}

/// «Detener» la respuesta en curso.
final class CoachReplyCancelled extends CoachChatEvent {
  const CoachReplyCancelled();
}

final class CoachProposalAccepted extends CoachChatEvent {
  const CoachProposalAccepted(this.proposalId);
  final String proposalId;
}

final class CoachProposalRejected extends CoachChatEvent {
  const CoachProposalRejected(this.proposalId);
  final String proposalId;
}

/// «Sí, borrar» (COA-008).
final class CoachHistoryCleared extends CoachChatEvent {
  const CoachHistoryCleared();
}

/// Se cerró el diálogo de borrado (limpia el error).
final class CoachDeleteDismissed extends CoachChatEvent {
  const CoachDeleteDismissed();
}

/// «Quiero ser Premium» (cupo agotado o receta solo Premium; simulado).
final class CoachPremiumRequested extends CoachChatEvent {
  const CoachPremiumRequested();
}

/// Un trozo de la respuesta [gen].
final class _ReplyChunkReceived extends CoachChatEvent {
  const _ReplyChunkReceived(this.gen, this.event);
  final int gen;
  final CoachReplyEvent event;
}

final class _ReplyCompleted extends CoachChatEvent {
  const _ReplyCompleted(this.gen, this.quota);
  final int gen;
  final CoachQuota quota;
}

final class _ReplyFailed extends CoachChatEvent {
  const _ReplyFailed(this.gen, this.failure);
  final int gen;
  final CoachFailure failure;
}
