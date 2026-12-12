part of 'coach_chat_bloc.dart';

enum CoachChatStatus { loading, ready, loadFailed }

/// Respuesta del coach: nada, esperando el primer trozo (tres puntos) o
/// llegando por partes.
enum CoachReplyPhase { idle, waiting, streaming }

enum CoachDeleteStatus { idle, deleting, failed }

/// Aviso emergente tras una acción.
enum CoachNotice {
  none,
  softened,
  moved,
  rested,
  historyCleared,
  premiumStarted,
}

final class CoachChatState {
  const CoachChatState({
    this.status = CoachChatStatus.loading,
    this.agentId,
    this.origin = CoachOrigin.tab,
    this.sessionId,
    this.agent,
    this.style,
    this.pickingStyle = false,
    this.pendingStyle,
    this.savingStyle = false,
    this.messages = const [],
    this.quota,
    this.reply = CoachReplyPhase.idle,
    this.failure,
    this.failedMessageId,
    this.deleteStatus = CoachDeleteStatus.idle,
    this.notice = CoachNotice.none,
    this.noticeId = 0,
    this.upsellId = 0,
  });

  final CoachChatStatus status;
  final String? agentId;
  final CoachOrigin origin;
  final String? sessionId;
  final CoachAgent? agent;
  final CoachStyle? style;

  /// Se ve el selector de estilo (primera vez o «Cambiar estilo»).
  final bool pickingStyle;
  final CoachStyle? pendingStyle;
  final bool savingStyle;
  final List<CoachMessage> messages;
  final CoachQuota? quota;
  final CoachReplyPhase reply;

  /// Por qué falló el último envío.
  final CoachFailure? failure;

  /// El mensaje de la persona que falló (bajo él va el aviso).
  final String? failedMessageId;
  final CoachDeleteStatus deleteStatus;
  final CoachNotice notice;

  /// Sube con cada aviso para mostrarlo aunque se repita.
  final int noticeId;

  /// Sube cada vez que el coach pide Premium (abre COA-010).
  final int upsellId;

  bool get replying => reply != CoachReplyPhase.idle;

  bool get quotaExhausted =>
      (quota?.exhausted ?? false) ||
      failure?.type == CoachFailureType.quotaExceeded;

  /// Se puede enviar (el texto se valida aparte).
  bool get canSend =>
      status == CoachChatStatus.ready &&
      !pickingStyle &&
      !replying &&
      !quotaExhausted;

  CoachMessage? messageById(String id) =>
      messages.where((m) => m.id == id).firstOrNull;

  PlanAdjustmentProposal? proposalById(String id) {
    for (final m in messages) {
      if (m.card case CoachProposalCard(:final proposal)
          when proposal.id == id) {
        return proposal;
      }
    }
    return null;
  }

  CoachChatState copyWith({
    CoachChatStatus? status,
    String? agentId,
    CoachOrigin? origin,
    String? Function()? sessionId,
    CoachAgent? agent,
    CoachStyle? Function()? style,
    bool? pickingStyle,
    CoachStyle? Function()? pendingStyle,
    bool? savingStyle,
    List<CoachMessage>? messages,
    CoachQuota? quota,
    CoachReplyPhase? reply,
    CoachFailure? Function()? failure,
    String? Function()? failedMessageId,
    CoachDeleteStatus? deleteStatus,
    CoachNotice? notice,
    int? noticeId,
    int? upsellId,
  }) => CoachChatState(
    status: status ?? this.status,
    agentId: agentId ?? this.agentId,
    origin: origin ?? this.origin,
    sessionId: sessionId != null ? sessionId() : this.sessionId,
    agent: agent ?? this.agent,
    style: style != null ? style() : this.style,
    pickingStyle: pickingStyle ?? this.pickingStyle,
    pendingStyle: pendingStyle != null ? pendingStyle() : this.pendingStyle,
    savingStyle: savingStyle ?? this.savingStyle,
    messages: messages ?? this.messages,
    quota: quota ?? this.quota,
    reply: reply ?? this.reply,
    failure: failure != null ? failure() : this.failure,
    failedMessageId: failedMessageId != null
        ? failedMessageId()
        : this.failedMessageId,
    deleteStatus: deleteStatus ?? this.deleteStatus,
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
    upsellId: upsellId ?? this.upsellId,
  );
}
