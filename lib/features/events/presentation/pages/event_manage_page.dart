import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_payment.dart';
import '../../domain/entities/event_ticket.dart';
import '../../domain/services/event_permissions.dart';
import '../../domain/validators/event_validators.dart';
import '../bloc/event_actions/event_actions_bloc.dart';
import '../bloc/event_manage/event_manage_bloc.dart';
import '../widgets/event_texts.dart';

/// Gestión del organizador: pagos (EVT-014), recordatorios (EVT-016),
/// «Inscribir asistente» (EVT-015) y la puerta (EVT-026).
class EventManagePage extends StatelessWidget {
  const EventManagePage({super.key, required this.args, this.onToggleTheme});

  final EventArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<EventManageBloc>()..add(EventManageStarted(args.eventId)),
      ),
      BlocProvider.value(value: sl<EventActionsBloc>()),
    ],
    child: _ManageView(args: args, onToggleTheme: onToggleTheme),
  );
}

class _ManageView extends StatelessWidget {
  const _ManageView({required this.args, this.onToggleTheme});

  final EventArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventManageBloc>();
    final state = context.watch<EventManageBloc>().state;
    final e = state.event;
    return ElsaPageScaffold(
      title: e?.name ?? s.eventManage,
      onToggleTheme: onToggleTheme,
      body: switch (state.status) {
        ManageStatus.loading => const ClubListSkeleton(),
        ManageStatus.failure => ClubState.error(
          title: s.eventLoadError,
          message: s.clubsErrorBody,
          actionLabel: s.retry,
          onAction: () => bloc.add(EventManageStarted(args.eventId)),
        ),
        ManageStatus.ready => _Body(state: state),
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final EventManageState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final e = state.event!;
    final t = context.elsaText;
    final p = state.payments;
    final r = state.reminders;
    final secondary = t.bodySm.copyWith(
      color: context.elsaColors.textSecondary,
    );
    Widget title(String text) =>
        Semantics(header: true, child: Text(text, style: t.titleMd));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaButton(
          label: s.eventRegisterAttendee,
          icon: ElsaIcons.plus,
          expand: true,
          onPressed: () => _register(context, e),
        ),
        if (EventPermissions.can(e, EventAction.checkIn)) ...[
          const SizedBox(height: ElsaSpace.space2),
          ElsaButton(
            label: s.eventValidateEntries,
            variant: ElsaButtonVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.checkIn,
              arguments: CheckInArgs(eventId: e.id),
            ),
          ),
        ] else if (e.qrEntry) ...[
          const SizedBox(height: ElsaSpace.space2),
          Text(s.eventDoorOpensAt(eventDoorOpens(e)), style: secondary),
        ],
        clubGap,
        title(s.eventPayments),
        const SizedBox(height: ElsaSpace.space2),
        if (p == null)
          ElsaNotice(message: s.eventPaymentsError, kind: ElsaNoticeKind.danger)
        else ...[
          Text(
            s.eventPaymentsSummary(
              p.approved,
              eventPrice(s, p.total),
              p.pending,
              p.review,
            ),
            style: t.bodySm,
          ),
          const SizedBox(height: ElsaSpace.space2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaTextLink(
              label: s.eventCheckWompi,
              onPressed: () => showElsaToast(context, message: s.comingSoon),
            ),
          ),
          const SizedBox(height: ElsaSpace.space2),
          for (final row in p.rows)
            ElsaAthleteRow(
              key: ValueKey(row.id),
              name: row.name,
              detail: [
                paymentStatusLabel(s, row.status),
                ticketMethodLabel(s, row.method),
                if (row.registeredBy case final by?) s.eventRegisteredBy(by),
                if (row.proDiscount > 0)
                  s.eventProDiscountAmount(eventPrice(s, row.proDiscount)),
              ].join(' · '),
            ),
        ],
        clubGap,
        title(s.eventReminders),
        const SizedBox(height: ElsaSpace.space2),
        if (r == null)
          ElsaNotice(
            message: s.eventRemindersError,
            kind: ElsaNoticeKind.danger,
          )
        else
          Text(
            s.eventReminderStats(r.sent, r.openedPercent, r.failed),
            style: t.bodySm,
          ),
      ],
    );
  }

  Future<void> _register(BuildContext context, Event e) async {
    final actions = context.read<EventActionsBloc>();
    final draft = await showElsaModal<AttendeeDraft>(
      context: context,
      builder: (_) => const _RegisterSheet(),
    );
    if (draft != null) actions.add(EventAttendeeRegistered(e, draft));
  }
}

/// «Inscribir asistente» (EVT-015).
class _RegisterSheet extends StatefulWidget {
  const _RegisterSheet();

  @override
  State<_RegisterSheet> createState() => _RegisterSheetState();
}

class _RegisterSheetState extends State<_RegisterSheet> {
  final _contact = TextEditingController();
  final _name = TextEditingController();
  TicketMethod _method = TicketMethod.cash;
  bool _tried = false;

  @override
  void dispose() {
    _contact.dispose();
    _name.dispose();
    super.dispose();
  }

  String? _error(AppStrings s) {
    if (!_tried) return null;
    final c = _contact.text.trim();
    if (c.isEmpty) return s.validationRequired;
    return c.contains('@') && !EventValidators.isEmail(c)
        ? s.eventInvalidEmail
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    final c = _contact.text.trim();
    return ElsaModal(
      title: s.eventRegisterAttendee,
      message: s.eventRegisterAttendeeBody,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaTextField(
            label: s.eventAttendeeContact,
            placeholder: s.eventAttendeeContactHint,
            controller: _contact,
            keyboardType: TextInputType.emailAddress,
            errorText: _error(s),
            onChanged: (_) => setState(() {}),
          ),
          if (EventValidators.isEmail(c)) ...[
            const SizedBox(height: ElsaSpace.space1),
            Text(s.eventRegisterWithEmail(c), style: context.elsaText.caption),
            const SizedBox(height: ElsaSpace.space2),
            ElsaTextField(label: s.eventAttendeeName, controller: _name),
          ],
          const SizedBox(height: ElsaSpace.space3),
          ElsaFieldLabel(s.eventAttendeeMethod),
          const SizedBox(height: ElsaSpace.space2),
          ElsaOptionGroup<TicketMethod>(
            options: {
              TicketMethod.cash: s.eventPaidCash,
              TicketMethod.courtesy: s.eventCourtesy,
            },
            selected: _method,
            semanticLabel: s.eventAttendeeMethod,
            onChanged: (v) => setState(() => _method = v),
          ),
        ],
      ),
      actions: [
        ElsaButton(
          label: s.eventRegisterAction,
          expand: true,
          onPressed: () {
            setState(() => _tried = true);
            if (_error(s) != null) return;
            nav.pop(
              AttendeeDraft(
                contact: _contact.text,
                name: _name.text,
                method: _method,
              ),
            );
          },
        ),
      ],
    );
  }
}
