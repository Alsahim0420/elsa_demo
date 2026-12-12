import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../goals/domain/usecases/start_premium.dart';
import '../../../domain/entities/coach_agent.dart';
import '../../../domain/entities/coach_card.dart';
import '../../../domain/entities/coach_failure.dart';
import '../../../domain/entities/coach_message.dart';
import '../../../domain/entities/coach_quota.dart';
import '../../../domain/entities/coach_reply.dart';
import '../../../domain/entities/plan_adjustment.dart';
import '../../../domain/repositories/coach_repository.dart';
import '../../../domain/usecases/accept_plan_proposal.dart';
import '../../../domain/usecases/cancel_coach_reply.dart';
import '../../../domain/usecases/choose_coach_style.dart';
import '../../../domain/usecases/clear_coach_history.dart';
import '../../../domain/usecases/open_conversation.dart';
import '../../../domain/usecases/reject_plan_proposal.dart';
import '../../../domain/usecases/retry_coach_message.dart';
import '../../../domain/usecases/send_coach_message.dart';
import '../../../domain/validators/coach_validators.dart';

part 'coach_chat_event.dart';
part 'coach_chat_state.dart';

/// Conversación con un agente (COA-004 a COA-008).
///
/// El mensaje de la persona aparece al instante; la respuesta llega por
/// partes como eventos internos ([_ReplyChunkReceived], [_ReplyCompleted],
/// [_ReplyFailed]). «Detener» y [close] cancelan la suscripción. Las
/// propuestas de ajuste solo cambian el plan si la persona confirma.
class CoachChatBloc extends Bloc<CoachChatEvent, CoachChatState> {
  CoachChatBloc({
    required this._open,
    required this._chooseStyle,
    required this._send,
    required this._retry,
    required this._cancel,
    required this._accept,
    required this._reject,
    required this._clearHistory,
    required this._startPremium,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const CoachChatState()) {
    on<CoachChatStarted>(_onStarted);
    on<CoachChatReloaded>(_onReloaded);
    on<CoachStyleSelected>(
      (e, emit) => emit(state.copyWith(pendingStyle: () => e.style)),
    );
    on<CoachStyleConfirmed>(_onStyleConfirmed);
    on<CoachStyleChangeRequested>(
      (e, emit) => emit(
        state.copyWith(pickingStyle: true, pendingStyle: () => state.style),
      ),
    );
    on<CoachMessageSent>(_onSent);
    on<CoachSuggestionTapped>(
      (e, emit) => _onSent(CoachMessageSent(e.text), emit),
    );
    on<CoachRetryRequested>(_onRetry);
    on<CoachReplyCancelled>(_onCancelled);
    on<_ReplyChunkReceived>(_onChunk);
    on<_ReplyCompleted>(_onCompleted);
    on<_ReplyFailed>(_onFailed);
    on<CoachProposalAccepted>(_onAccepted);
    on<CoachProposalRejected>(_onRejected);
    on<CoachHistoryCleared>(_onHistoryCleared);
    on<CoachDeleteDismissed>(
      (e, emit) => emit(state.copyWith(deleteStatus: CoachDeleteStatus.idle)),
    );
    on<CoachPremiumRequested>(_onPremium);
  }

  final OpenConversation _open;
  final ChooseCoachStyle _chooseStyle;
  final SendCoachMessage _send;
  final RetryCoachMessage _retry;
  final CancelCoachReply _cancel;
  final AcceptPlanProposal _accept;
  final RejectPlanProposal _reject;
  final ClearCoachHistory _clearHistory;
  final StartPremium _startPremium;
  final DateTime Function() _now;

  StreamSubscription<CoachReplyEvent>? _sub;

  /// Sube con cada respuesta: los trozos de una respuesta vieja (cancelada)
  /// se ignoran.
  var _gen = 0;
  var _seq = 0;

  /// Mensaje de la persona que espera respuesta y respuesta en curso.
  String? _userId;
  String? _replyId;

  String get _agentId => state.agentId ?? CoachAgent.coachId;

  // ── Carga ─────────────────────────────────────────────────────────────

  Future<void> _onStarted(
    CoachChatStarted e,
    Emitter<CoachChatState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CoachChatStatus.loading,
        agentId: e.agentId,
        origin: e.origin,
        sessionId: () => e.sessionId,
      ),
    );
    await _load(emit);
  }

  Future<void> _onReloaded(
    CoachChatReloaded e,
    Emitter<CoachChatState> emit,
  ) async {
    emit(state.copyWith(status: CoachChatStatus.loading));
    await _load(emit);
  }

  Future<void> _load(Emitter<CoachChatState> emit) async {
    switch (await _open(_agentId)) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: CoachChatStatus.ready,
            agent: value.agent,
            style: () => value.style,
            pickingStyle: value.style == null,
            pendingStyle: () => value.style,
            messages: value.messages,
            quota: value.quota,
          ),
        );
      case Err():
        emit(state.copyWith(status: CoachChatStatus.loadFailed));
    }
  }

  // ── Estilo ────────────────────────────────────────────────────────────

  Future<void> _onStyleConfirmed(
    CoachStyleConfirmed e,
    Emitter<CoachChatState> emit,
  ) async {
    final style = state.pendingStyle;
    if (style == null || state.savingStyle) return;
    emit(state.copyWith(savingStyle: true));
    switch (await _chooseStyle(ChooseCoachStyleParams(_agentId, style))) {
      case Ok(:final value):
        emit(
          state.copyWith(
            savingStyle: false,
            style: () => style,
            pickingStyle: false,
            messages: [...state.messages, value],
          ),
        );
      case Err():
        emit(state.copyWith(savingStyle: false));
    }
  }

  // ── Enviar, reenviar y detener ────────────────────────────────────────

  void _onSent(CoachMessageSent e, Emitter<CoachChatState> emit) {
    if (!state.canSend || CoachValidators.message(e.text) != null) return;
    final message = CoachMessage(
      id: 'u-${_now().microsecondsSinceEpoch}-${++_seq}',
      role: CoachRole.user,
      text: e.text.trim(),
      sentAt: _now(),
      status: CoachMessageStatus.sending,
    );
    emit(
      state.copyWith(
        messages: [...state.messages, message],
        reply: CoachReplyPhase.waiting,
        failure: () => null,
        failedMessageId: () => null,
      ),
    );
    _listen(message, _send(_request(message)));
  }

  void _onRetry(CoachRetryRequested e, Emitter<CoachChatState> emit) {
    final id = state.failedMessageId;
    final failure = state.failure;
    if (id == null || failure == null || !failure.canRetry) return;
    if (state.reply != CoachReplyPhase.idle) return;
    final message = state.messageById(id);
    if (message == null) return;
    emit(
      state.copyWith(
        messages: _update(
          id,
          (m) => m.copyWith(status: CoachMessageStatus.sending),
        ),
        reply: CoachReplyPhase.waiting,
        failure: () => null,
        failedMessageId: () => null,
      ),
    );
    _listen(message, _retry(_request(message)));
  }

  CoachSendRequest _request(CoachMessage m) => CoachSendRequest(
    agentId: _agentId,
    messageId: m.id,
    text: m.text,
    origin: state.origin,
    sessionId: state.sessionId,
  );

  void _listen(CoachMessage message, Stream<CoachReplyEvent> stream) {
    unawaited(_sub?.cancel());
    final gen = ++_gen;
    _userId = message.id;
    _replyId = null;
    var finished = false;
    _sub = stream.listen(
      (event) {
        switch (event) {
          case CoachReplyDone(:final quota):
            finished = true;
            add(_ReplyCompleted(gen, quota));
          case CoachReplyFailed(:final failure):
            finished = true;
            add(_ReplyFailed(gen, failure));
          default:
            add(_ReplyChunkReceived(gen, event));
        }
      },
      onDone: () {
        if (!finished) {
          add(
            _ReplyFailed(gen, const CoachFailure(CoachFailureType.interrupted)),
          );
        }
      },
    );
  }

  Future<void> _onCancelled(
    CoachReplyCancelled e,
    Emitter<CoachChatState> emit,
  ) async {
    if (state.reply == CoachReplyPhase.idle) return;
    _gen++;
    final sub = _sub;
    _sub = null;
    final replyId = _replyId;
    final userId = _userId;
    final reply = replyId == null ? null : state.messageById(replyId);
    var messages = state.messages;
    if (reply != null) {
      messages = reply.text.isEmpty
          ? [
              for (final m in messages)
                if (m.id != replyId) m,
            ]
          : _update(
              replyId!,
              (m) => m.copyWith(status: CoachMessageStatus.cancelled),
            );
    }
    if (userId != null) {
      messages = [
        for (final m in messages)
          m.id == userId ? m.copyWith(status: CoachMessageStatus.done) : m,
      ];
    }
    emit(state.copyWith(messages: messages, reply: CoachReplyPhase.idle));
    await sub?.cancel();
    await _cancel(_agentId);
  }

  void _onChunk(_ReplyChunkReceived e, Emitter<CoachChatState> emit) {
    if (e.gen != _gen) return;
    switch (e.event) {
      case CoachReplyStarted(:final messageId, :final sentAt):
        _replyId = messageId;
        emit(
          state.copyWith(
            messages: [
              for (final m in state.messages)
                m.id == _userId
                    ? m.copyWith(status: CoachMessageStatus.done)
                    : m,
              CoachMessage(
                id: messageId,
                role: CoachRole.coach,
                text: '',
                sentAt: sentAt,
                status: CoachMessageStatus.streaming,
              ),
            ],
          ),
        );
      case CoachReplyDelta(:final text):
        final id = _replyId;
        if (id == null) return;
        emit(
          state.copyWith(
            messages: _update(id, (m) => m.copyWith(text: m.text + text)),
            reply: CoachReplyPhase.streaming,
          ),
        );
      case CoachReplySuggestions(:final items):
        final id = _replyId;
        if (id == null) return;
        emit(
          state.copyWith(
            messages: _update(id, (m) => m.copyWith(suggestions: items)),
          ),
        );
      case CoachReplyCard(:final card):
        final id = _replyId;
        if (id == null) return;
        emit(
          state.copyWith(
            messages: _update(id, (m) => m.copyWith(card: card)),
            upsellId: card is CoachPremiumRequiredCard
                ? state.upsellId + 1
                : null,
          ),
        );
      case CoachReplyDone() || CoachReplyFailed():
        break;
    }
  }

  void _onCompleted(_ReplyCompleted e, Emitter<CoachChatState> emit) {
    if (e.gen != _gen) return;
    final id = _replyId;
    _sub = null;
    emit(
      state.copyWith(
        messages: id == null
            ? state.messages
            : _update(id, (m) => m.copyWith(status: CoachMessageStatus.done)),
        quota: e.quota,
        reply: CoachReplyPhase.idle,
      ),
    );
  }

  void _onFailed(_ReplyFailed e, Emitter<CoachChatState> emit) {
    if (e.gen != _gen) return;
    final replyId = _replyId;
    final userId = _userId;
    _sub = null;
    final status = e.failure.type == CoachFailureType.rejected
        ? CoachMessageStatus.rejected
        : CoachMessageStatus.failed;
    emit(
      state.copyWith(
        messages: [
          for (final m in state.messages)
            if (m.id == userId)
              m.copyWith(status: status)
            else if (m.id != replyId)
              m,
        ],
        reply: CoachReplyPhase.idle,
        failure: () => e.failure,
        failedMessageId: () => userId,
        quota: e.failure.quota,
      ),
    );
  }

  // ── Propuestas ────────────────────────────────────────────────────────

  Future<void> _onAccepted(
    CoachProposalAccepted e,
    Emitter<CoachChatState> emit,
  ) async {
    final p = state.proposalById(e.proposalId);
    if (p == null || !p.isOpen) return;
    emit(_withProposal(p.copyWith(status: ProposalStatus.applying)));
    switch (await _accept(ProposalParams(_agentId, p))) {
      case Ok(:final value):
        emit(
          _withProposal(value).copyWith(
            notice: switch (p.kind) {
              PlanAdjustmentKind.soften => CoachNotice.softened,
              PlanAdjustmentKind.move => CoachNotice.moved,
              PlanAdjustmentKind.rest => CoachNotice.rested,
            },
            noticeId: state.noticeId + 1,
          ),
        );
      case Err():
        emit(_withProposal(p.copyWith(status: ProposalStatus.failed)));
    }
  }

  Future<void> _onRejected(
    CoachProposalRejected e,
    Emitter<CoachChatState> emit,
  ) async {
    final p = state.proposalById(e.proposalId);
    if (p == null || !p.isOpen) return;
    emit(_withProposal(p.copyWith(status: ProposalStatus.rejected)));
    await _reject(ProposalParams(_agentId, p));
  }

  CoachChatState _withProposal(PlanAdjustmentProposal p) => state.copyWith(
    messages: [
      for (final m in state.messages)
        switch (m.card) {
          CoachProposalCard(:final proposal) when proposal.id == p.id =>
            m.copyWith(card: CoachProposalCard(p)),
          _ => m,
        },
    ],
  );

  // ── Historial y Premium ───────────────────────────────────────────────

  Future<void> _onHistoryCleared(
    CoachHistoryCleared e,
    Emitter<CoachChatState> emit,
  ) async {
    if (state.deleteStatus == CoachDeleteStatus.deleting) return;
    if (state.reply != CoachReplyPhase.idle) {
      await _onCancelled(const CoachReplyCancelled(), emit);
    }
    emit(state.copyWith(deleteStatus: CoachDeleteStatus.deleting));
    switch (await _clearHistory(_agentId)) {
      case Ok():
        emit(
          state.copyWith(
            deleteStatus: CoachDeleteStatus.idle,
            messages: const [],
            style: () => null,
            pendingStyle: () => null,
            pickingStyle: true,
            failure: () => null,
            failedMessageId: () => null,
            notice: CoachNotice.historyCleared,
            noticeId: state.noticeId + 1,
          ),
        );
      case Err():
        emit(state.copyWith(deleteStatus: CoachDeleteStatus.failed));
    }
  }

  Future<void> _onPremium(
    CoachPremiumRequested e,
    Emitter<CoachChatState> emit,
  ) async {
    if (await _startPremium(const NoParams()) is! Ok) return;
    final q = state.quota;
    final quotaFailure = state.failure?.type == CoachFailureType.quotaExceeded;
    emit(
      state.copyWith(
        quota: q == null
            ? null
            : CoachQuota(
                used: q.used,
                limit: CoachQuota.premiumLimit,
                resetsAt: q.resetsAt,
              ),
        failure: quotaFailure ? () => null : null,
        failedMessageId: quotaFailure ? () => null : null,
        notice: CoachNotice.premiumStarted,
        noticeId: state.noticeId + 1,
      ),
    );
  }

  List<CoachMessage> _update(
    String id,
    CoachMessage Function(CoachMessage) f,
  ) => [for (final m in state.messages) m.id == id ? f(m) : m];

  @override
  Future<void> close() async {
    _gen++;
    await _sub?.cancel();
    _sub = null;
    return super.close();
  }
}
