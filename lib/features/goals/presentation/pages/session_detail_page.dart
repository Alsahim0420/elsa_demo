import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/session.dart';
import '../../domain/validators/goal_validators.dart';
import '../bloc/session_detail/session_detail_bloc.dart';
import '../widgets/goals_page_scaffold.dart';
import '../widgets/goals_texts.dart';
import '../widgets/premium_sheet.dart';

/// `OBJ-010/009 · Detalle de la sesión`: planeada, hecha (con «Deshacer ·
/// 72h») o saltada. «Reprogramar» abre `OBJ-011` con Premium o la hoja
/// Premium con Free.
class SessionDetailPage extends StatelessWidget {
  const SessionDetailPage({super.key, required this.args, this.onToggleTheme});

  final SessionArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<SessionDetailBloc>()..add(SessionDetailStarted(args.sessionId)),
    child: _SessionView(onToggleTheme: onToggleTheme),
  );
}

class _SessionView extends StatelessWidget {
  const _SessionView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  static Future<void> reschedule(BuildContext context) async {
    final bloc = context.read<SessionDetailBloc>();
    final state = bloc.state;
    if (!state.isPremium) {
      if (await showPremiumSheet(context)) {
        bloc.add(const SessionPremiumRequested());
      }
      return;
    }
    if (!context.mounted) return;
    final date = await showElsaModal<DateTime>(
      context: context,
      builder: (_) =>
          RescheduleSheet(session: state.session!, today: state.now),
    );
    if (date != null) bloc.add(SessionRescheduleSubmitted(date));
  }

  /// «Enviar al dispositivo»: con Free, antes la hoja Premium (ACT-005).
  Future<void> send(BuildContext context) async {
    final bloc = context.read<SessionDetailBloc>();
    if (!bloc.state.isPremium) {
      if (await showPremiumSheet(context, reason: PremiumReason.sendToDevice)) {
        bloc.add(const SessionPremiumRequested());
      }
      return;
    }
    bloc.add(const SessionSendPressed());
  }

  void _notify(BuildContext context, SessionDetailState state) {
    final s = context.strings;
    final bloc = context.read<SessionDetailBloc>();
    switch (state.notice) {
      case SessionNotice.markedDone:
        showElsaToast(
          context,
          message: s.sessionMarkedDone,
          actionLabel: state.canUndo ? s.undo72h : null,
          onAction: state.canUndo
              ? () => bloc.add(const SessionUndoPressed())
              : null,
        );
      case SessionNotice.skipped:
        showElsaToast(context, message: s.sessionSkippedNotice);
      case SessionNotice.undone:
        showElsaToast(context, message: s.sessionUndone);
      case SessionNotice.moved:
        showElsaToast(context, message: s.sessionMoved);
      case SessionNotice.sent:
        showElsaToast(context, message: s.sessionSent);
      case SessionNotice.sendFailed:
        showElsaToast(
          context,
          message: s.sessionSendFailed,
          status: ElsaStatus.danger,
        );
      case SessionNotice.premium:
        showElsaToast(context, message: s.premiumActivated);
      case SessionNotice.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<SessionDetailBloc>();
    return BlocConsumer<SessionDetailBloc, SessionDetailState>(
      listenWhen: (a, b) => a.noticeId != b.noticeId,
      listener: _notify,
      builder: (context, state) {
        final session = state.session;
        return GoalsPageScaffold(
          title: session == null ? '' : s.sessionTitleOf(session),
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            SessionDetailStatus.loading => const GoalsLoadingView(),
            SessionDetailStatus.failure => GoalsErrorView(
              message: s.goalFailure(state.failure) ?? s.goalsLoadFailed,
              onRetry: () => bloc.add(SessionDetailStarted(state.sessionId)),
            ),
            SessionDetailStatus.ready => _SessionBody(state: state),
          },
          actions: session == null
              ? const []
              : _actions(context, state, session),
        );
      },
    );
  }

  List<Widget> _actions(
    BuildContext context,
    SessionDetailState state,
    PlannedSession session,
  ) {
    final s = context.strings;
    final bloc = context.read<SessionDetailBloc>();
    final busy = state.isBusy;
    return switch (session.status) {
      SessionStatus.planned => [
        ElsaButton(
          label: s.reschedule,
          expand: true,
          loading: state.action == SessionAction.moving,
          onPressed: busy ? null : () => reschedule(context),
        ),
        ElsaButton(
          label: s.sendToDevice,
          variant: ElsaButtonVariant.outlineBrand,
          expand: true,
          loading: state.action == SessionAction.sending,
          onPressed: busy ? null : () => send(context),
        ),
        // Propuestos: completar u omitir desde aquí (Penpot no lo muestra).
        Row(
          children: [
            Expanded(
              child: ElsaButton(
                label: s.markDone,
                variant: ElsaButtonVariant.text,
                loading: state.action == SessionAction.marking,
                onPressed: busy
                    ? null
                    : () => bloc.add(const SessionMarkDonePressed()),
              ),
            ),
            Expanded(
              child: ElsaButton(
                label: s.skipSession,
                variant: ElsaButtonVariant.text,
                loading: state.action == SessionAction.skipping,
                onPressed: busy
                    ? null
                    : () => bloc.add(const SessionSkipPressed()),
              ),
            ),
          ],
        ),
      ],
      SessionStatus.done => [
        // Propuesto: Penpot no trae cómo se publica una actividad.
        ElsaButton(
          label: s.composeActivityTitle,
          expand: true,
          onPressed: busy
              ? null
              : () => Navigator.of(context).pushNamed(
                  AppRoutes.composePost,
                  arguments: ComposePostArgs(sessionId: session.id),
                ),
        ),
        if (state.canUndo)
          ElsaButton(
            label: s.undo72h,
            variant: ElsaButtonVariant.text,
            expand: true,
            onPressed: busy ? null : () => bloc.add(const SessionUndoPressed()),
          ),
      ],
      SessionStatus.skipped => [
        ElsaButton(
          label: s.markDone,
          expand: true,
          loading: state.action == SessionAction.marking,
          onPressed: busy
              ? null
              : () => bloc.add(const SessionMarkDonePressed()),
        ),
        ElsaButton(
          label: s.rescheduleAgain,
          variant: ElsaButtonVariant.outlineNeutral,
          expand: true,
          onPressed: busy ? null : () => reschedule(context),
        ),
        Center(
          child: ElsaLinkArrow(
            label: s.talkToCoach,
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.coachChat,
              arguments: CoachChatArgs(sessionId: state.session?.id),
            ),
          ),
        ),
      ],
    };
  }
}

class _SessionBody extends StatelessWidget {
  const _SessionBody({required this.state});

  final SessionDetailState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<SessionDetailBloc>();
    final session = state.session!;
    final failure = s.goalFailure(state.failure);
    final status = switch (session.status) {
      SessionStatus.planned => ElsaStatus.info,
      SessionStatus.done => ElsaStatus.success,
      SessionStatus.skipped => ElsaStatus.warning,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ElsaBadge(
              label: s.sessionStatusLabel(session.status),
              status: status,
            ),
            const SizedBox(width: ElsaSpace.space2),
            Text(
              s.weekdayDayMonth(session.date),
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (session.status == SessionStatus.skipped) ...[
          ElsaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.skippedTitle, style: t.titleMd),
                const SizedBox(height: ElsaSpace.space1),
                Text(
                  s.skippedMessage,
                  style: t.bodySm.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: ElsaSpace.space3),
                Text(s.skipReasonLabel, style: t.labelSemibold),
                const SizedBox(height: ElsaSpace.space1),
                Text(
                  session.skipReason ?? s.noSkipReason,
                  style: t.bodySm.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: ElsaSpace.space4),
        ],
        ElsaListGroup(
          rows: [
            ElsaListRow(
              label: s.sessionModeLabel,
              value: session.modes.map(s.modeName).join(' · '),
            ),
            ElsaListRow(label: s.targetLoad, value: s.tss(session.tss)),
          ],
        ),
        if (session.modes.length > 1) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaSegmented<SessionMode>(
            semanticLabel: s.sessionModeLabel,
            options: {for (final m in session.modes) m: s.modeName(m)},
            selected: state.mode,
            onChanged: (m) => bloc.add(SessionModeChanged(m)),
          ),
        ],
        for (final block in session.blocks) ...[
          const SizedBox(height: ElsaSpace.space6),
          GoalsSectionTitle(s.blockName(block.kind)),
          const SizedBox(height: ElsaSpace.space3),
          ElsaSessionProfile(
            label: s.blockName(block.kind),
            caption: s.blockCaption(block.minutes, block.zone),
          ),
        ],
        if (session.status == SessionStatus.planned &&
            DateUtils.isSameDay(session.date, state.now)) ...[
          const SizedBox(height: ElsaSpace.space6),
          // Propuesto: entrada a «Compartir mi ubicación» (ACT-007).
          Center(
            child: ElsaLinkArrow(
              label: s.shareLocation,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.shareLocation),
            ),
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaNotice(kind: ElsaNoticeKind.danger, message: failure),
        ],
      ],
    );
  }
}

/// `OBJ-011 · Reprogramar sesión`: los 7 días de esta semana; los pasados
/// y el día actual de la sesión no se pueden elegir. Devuelve el día con
/// «Mover sesión».
class RescheduleSheet extends StatefulWidget {
  const RescheduleSheet({
    super.key,
    required this.session,
    required this.today,
  });

  final PlannedSession session;
  final DateTime today;

  @override
  State<RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<RescheduleSheet> {
  DateTime? _day;
  bool _showError = false;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    final today = DateUtils.dateOnly(widget.today);
    final current = DateUtils.dateOnly(widget.session.date);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final week = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    final labels = s.weekdayShort;
    final error = _showError ? s.goalError(GoalValidators.day(_day)) : null;

    return ElsaModal(
      title: s.rescheduleTitle,
      message: s.rescheduleMessage,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaListGroup(
            rows: [
              ElsaListRow(label: s.todayIn, value: s.weekdayDayMonth(current)),
            ],
          ),
          const SizedBox(height: ElsaSpace.space4),
          GoalsOverline(s.newDay),
          const SizedBox(height: ElsaSpace.space2),
          Wrap(
            spacing: ElsaSpace.space2,
            runSpacing: ElsaSpace.space2,
            children: [
              for (var i = 0; i < week.length; i++)
                ElsaChip(
                  label: labels[i],
                  selected: _day == week[i],
                  onSelected:
                      week[i].isBefore(today) ||
                          DateUtils.isSameDay(week[i], current)
                      ? null
                      : (_) => setState(() => _day = week[i]),
                ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(error, style: t.caption.copyWith(color: c.statusDangerFg)),
          ],
        ],
      ),
      actions: [
        ElsaButton(
          label: s.moveSession,
          expand: true,
          onPressed: () {
            if (_day == null) {
              setState(() => _showError = true);
            } else {
              nav.pop(_day);
            }
          },
        ),
      ],
    );
  }
}
