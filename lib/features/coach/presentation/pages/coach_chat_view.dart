import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/coach_agent.dart';
import '../../domain/entities/coach_card.dart';
import '../../domain/entities/coach_failure.dart';
import '../../domain/entities/coach_message.dart';
import '../../domain/validators/coach_validators.dart';
import '../bloc/coach_chat/coach_chat_bloc.dart';
import '../widgets/coach_dialogs.dart';
import '../widgets/coach_texts.dart';

/// Conversación con un agente (COA-004): barra «‹ Nombre · Coach IA ⋯ ☀»,
/// mensajes y el campo abajo. Va dentro de la pestaña Coach (con la
/// navegación inferior, como en Penpot) o sola en `/coach/conversacion`.
class CoachChatView extends StatelessWidget {
  const CoachChatView({
    super.key,
    required this.agentId,
    required this.onBack,
    this.origin = CoachOrigin.tab,
    this.sessionId,
    this.onToggleTheme,
  });

  final String agentId;
  final CoachOrigin origin;
  final String? sessionId;
  final VoidCallback onBack;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<CoachChatBloc>()
      ..add(CoachChatStarted(agentId, origin: origin, sessionId: sessionId)),
    child: _ChatScreen(onBack: onBack, onToggleTheme: onToggleTheme),
  );
}

class _ChatScreen extends StatelessWidget {
  const _ChatScreen({required this.onBack, this.onToggleTheme});

  final VoidCallback onBack;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<CoachChatBloc>();
    final state = context.watch<CoachChatBloc>().state;
    final agent = state.agent;

    return MultiBlocListener(
      listeners: [
        BlocListener<CoachChatBloc, CoachChatState>(
          listenWhen: (a, b) => a.noticeId != b.noticeId,
          listener: (context, state) {
            final message = s.coachNotice(state.notice);
            if (message != null) showElsaToast(context, message: message);
          },
        ),
        BlocListener<CoachChatBloc, CoachChatState>(
          listenWhen: (a, b) => a.upsellId != b.upsellId,
          listener: (context, _) => showRecipesUpsell(context, bloc),
        ),
      ],
      child: Column(
        children: [
          ElsaTitleBar(
            title: agent == null
                ? ''
                : s.coachChatTitle(agent.name, s.coachRole(agent.role)),
            onBack: onBack,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.status == CoachChatStatus.ready)
                  Builder(
                    builder: (anchor) => ElsaIconButton(
                      icon: ElsaIcons.dotsThreeOutline,
                      semanticLabel: s.coachMoreOptions,
                      onPressed: () => _openMenu(context, anchor, bloc),
                    ),
                  ),
                if (onToggleTheme != null)
                  ElsaThemeToggle(onPressed: onToggleTheme!),
              ],
            ),
          ),
          Expanded(
            child: switch (state.status) {
              CoachChatStatus.loading => const Center(child: ElsaLoadingElsa()),
              CoachChatStatus.loadFailed => Padding(
                padding: const EdgeInsets.all(ElsaSpace.space4),
                child: ElsaScreenState(
                  kind: ElsaScreenStateKind.error,
                  title: s.coachLoadFailed,
                  message: s.errorGeneric,
                  actionLabel: s.retry,
                  onAction: () => bloc.add(const CoachChatReloaded()),
                ),
              ),
              CoachChatStatus.ready => const _Thread(),
            },
          ),
          if (state.status == CoachChatStatus.ready)
            _Composer(placeholder: s.coachInputPlaceholder(agent?.name ?? '')),
        ],
      ),
    );
  }

  Future<void> _openMenu(
    BuildContext context,
    BuildContext anchor,
    CoachChatBloc bloc,
  ) async {
    final s = context.strings;
    final choice = await showElsaContextMenu<int>(
      context: context,
      anchor: anchor,
      items: [
        ElsaContextMenuItem(value: 0, label: s.coachChangeStyle),
        ElsaContextMenuItem(value: 1, label: s.coachDeleteHistory),
      ],
    );
    if (!context.mounted) return;
    switch (choice) {
      case 0:
        bloc.add(const CoachStyleChangeRequested());
      case 1:
        await showDeleteHistoryDialog(context, bloc);
    }
  }
}

/// Hilo de mensajes. Baja solo al último mensaje si la persona ya estaba
/// abajo; si subió a leer, no la mueve.
class _Thread extends StatefulWidget {
  const _Thread();

  @override
  State<_Thread> createState() => _ThreadState();
}

class _ThreadState extends State<_Thread> {
  final _scroll = ScrollController();
  var _atBottom = true;

  /// Margen para contar como «abajo».
  static const _bottomSlack = 48.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.hasClients) {
        _atBottom = _scroll.position.extentAfter < _bottomSlack;
      }
    });
    _followBottom(force: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _followBottom({bool force = false}) {
    if (!force && !_atBottom) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
      _atBottom = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<CoachChatBloc>();

    return BlocConsumer<CoachChatBloc, CoachChatState>(
      listenWhen: (a, b) =>
          a.messages != b.messages ||
          a.reply != b.reply ||
          a.pickingStyle != b.pickingStyle ||
          a.quotaExhausted != b.quotaExhausted,
      listener: (context, state) {
        // Un mensaje nuevo de la persona siempre baja al final.
        final last = state.messages.lastOrNull;
        final sent =
            last?.role == CoachRole.user &&
            last?.status == CoachMessageStatus.sending;
        _followBottom(force: sent);
      },
      builder: (context, state) {
        final agent = state.agent;
        final lastCoach = state.messages
            .where((m) => m.role == CoachRole.coach)
            .lastOrNull;
        final items = <Widget>[
          Text(
            s.coachHealthDisclaimer,
            style: context.elsaText.label,
            textAlign: TextAlign.center,
          ),
          for (final m in state.messages) ...[
            if (m.role == CoachRole.user)
              ElsaChatBubble(
                key: ValueKey(m.id),
                author: ElsaChatAuthor.user,
                text: m.text,
                time: s.coachTime(m.sentAt),
              )
            else if (m.text.isNotEmpty)
              ElsaChatBubble(
                key: ValueKey(m.id),
                author: ElsaChatAuthor.coach,
                title: agent?.name,
                text: m.text,
                time: s.coachTime(m.sentAt),
              ),
            if (m.id == state.failedMessageId && state.failure != null)
              _FailureNotice(
                failure: state.failure!,
                onRetry: () => bloc.add(const CoachRetryRequested()),
              ),
            if (m.card != null && m.status == CoachMessageStatus.done)
              _CardView(card: m.card!),
            if (m == lastCoach &&
                m.suggestions.isNotEmpty &&
                m.status == CoachMessageStatus.done &&
                !state.replying)
              ElsaChatSuggestions(
                suggestions: m.suggestions,
                onSelected: state.canSend
                    ? (text) => bloc.add(CoachSuggestionTapped(text))
                    : null,
              ),
          ],
          if (state.replying) const ElsaTypingIndicator(),
          if (state.pickingStyle) const _StylePicker(),
          if (state.quotaExhausted) _QuotaNotice(state: state),
        ];

        return ListView.separated(
          controller: _scroll,
          padding: const EdgeInsets.all(ElsaSpace.space4),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: ElsaSpace.space5),
          itemBuilder: (_, i) => items[i],
        );
      },
    );
  }
}

/// Aviso bajo el mensaje que no salió (COA-004): rojo con «Reenviar»,
/// rojo sin reenviar (rechazado) o azul «no disponible».
class _FailureNotice extends StatelessWidget {
  const _FailureNotice({required this.failure, required this.onRetry});

  final CoachFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return switch (failure.type) {
      CoachFailureType.quotaExceeded ||
      CoachFailureType.invalidMessage => const SizedBox.shrink(),
      CoachFailureType.offline => ElsaNotice(
        message: s.coachUnavailable,
        kind: ElsaNoticeKind.info,
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaNotice(message: s.coachSendFailed, kind: ElsaNoticeKind.danger),
          if (failure.canRetry) ...[
            const SizedBox(height: ElsaSpace.space3),
            Center(
              child: ElsaButton(
                label: s.coachResend,
                variant: ElsaButtonVariant.text,
                onPressed: onRetry,
              ),
            ),
          ],
        ],
      ),
    };
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.card});

  final CoachCard card;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<CoachChatBloc>();
    return switch (card) {
      CoachProposalCard(:final proposal) => ElsaProposalCard(
        title: s.coachProposalTitle(proposal.kind),
        rows: s.coachProposalRows(proposal),
        explanation: proposal.explanation,
        state: proposalState(proposal.status),
        confirmLabel: s.coachConfirm,
        cancelLabel: s.cancel,
        appliedLabel: s.coachApplied,
        rejectedLabel: s.coachRejected,
        errorText: s.coachApplyFailed,
        onConfirm: () => bloc.add(CoachProposalAccepted(proposal.id)),
        onCancel: () => bloc.add(CoachProposalRejected(proposal.id)),
      ),
      final CoachSessionSummaryCard c => ElsaChatDataCard(
        title: c.title,
        rows: s.coachSummaryRows(c),
      ),
      CoachMetricsCard(:final title, :final metrics) => ElsaChatDataCard(
        title: title,
        rows: [for (final m in metrics) ElsaDataRow(m.label, m.value)],
      ),
      CoachPremiumRequiredCard() => const SizedBox.shrink(),
    };
  }
}

/// «Elige tu estilo de coaching» (COA-005).
class _StylePicker extends StatelessWidget {
  const _StylePicker();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<CoachChatBloc>();
    final state = context.watch<CoachChatBloc>().state;
    final selected = state.pendingStyle?.index;
    return ElsaChatOptionCard(
      title: s.coachStyleTitle,
      subtitle: s.coachStyleSubtitle,
      options: s.coachStyleOptions,
      selected: selected,
      onSelected: state.savingStyle
          ? null
          : (i) => bloc.add(CoachStyleSelected(CoachStyle.values[i])),
      confirmLabel: s.coachStyleConfirm,
      loading: state.savingStyle,
      onConfirm: selected == null
          ? null
          : () => bloc.add(const CoachStyleConfirmed()),
    );
  }
}

/// «Usaste tu mensaje de hoy» (COA-007).
class _QuotaNotice extends StatelessWidget {
  const _QuotaNotice({required this.state});

  final CoachChatState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final quota = state.quota;
    final premium = quota?.isPremium ?? false;
    return ElsaQuotaCard(
      title: premium ? s.coachQuotaPremium(quota!.limit) : s.coachQuotaFree,
      body: s.coachQuotaBack,
      actionLabel: premium ? null : s.wantPro,
      onAction: () async {
        final bloc = context.read<CoachChatBloc>();
        if (await requestPro(context, ProFeature.coachMessages) &&
            !bloc.isClosed) {
          bloc.add(const CoachProUnlocked());
        }
      },
    );
  }
}

/// Campo del chat: enviar se habilita con texto válido y sin respuesta en
/// curso; mientras responde, «Detener».
class _Composer extends StatefulWidget {
  const _Composer({required this.placeholder});

  final String placeholder;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<CoachChatBloc>();
    final state = context.watch<CoachChatBloc>().state;
    final error = CoachValidators.message(_controller.text);
    final canSend = state.canSend && error == null;

    return ElsaChatInput(
      controller: _controller,
      placeholder: widget.placeholder,
      replying: state.replying,
      sendLabel: s.coachSend,
      stopLabel: s.coachStop,
      errorText: error == CoachMessageError.tooLong
          ? s.coachTooLong(CoachValidators.maxLength)
          : null,
      onStop: () => bloc.add(const CoachReplyCancelled()),
      onSend: canSend
          ? () {
              bloc.add(CoachMessageSent(_controller.text));
              _controller.clear();
            }
          : null,
    );
  }
}
