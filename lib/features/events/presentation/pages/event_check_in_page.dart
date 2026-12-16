import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../domain/entities/event_door.dart';
import '../../domain/entities/event_ticket.dart';
import '../bloc/event_check_in/event_check_in_bloc.dart';
import '../widgets/event_texts.dart';

/// «Validar entradas» (EVT-026): Staff → elegir evento → lector, sin QR y
/// resultados.
class EventCheckInPage extends StatelessWidget {
  const EventCheckInPage({
    super.key,
    this.args = const CheckInArgs(),
    this.onToggleTheme,
  });

  final CheckInArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<EventCheckInBloc>()..add(CheckInStarted(eventId: args.eventId)),
    child: _CheckInView(args: args, onToggleTheme: onToggleTheme),
  );
}

class _CheckInView extends StatelessWidget {
  const _CheckInView({required this.args, this.onToggleTheme});

  final CheckInArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventCheckInBloc>();
    final state = context.watch<EventCheckInBloc>().state;
    return MultiBlocListener(
      listeners: [
        BlocListener<EventCheckInBloc, EventCheckInState>(
          listenWhen: (a, b) => a.scanUnavailableId != b.scanUnavailableId,
          listener: (context, _) =>
              showElsaToast(context, message: s.eventScanUnavailable),
        ),
        BlocListener<EventCheckInBloc, EventCheckInState>(
          listenWhen: (a, b) => a.failedId != b.failedId,
          listener: (context, state) => showElsaToast(
            context,
            message: state.failure == null
                ? s.eventActionFailed
                : eventFailureText(s, state.failure!),
            status: ElsaStatus.danger,
          ),
        ),
      ],
      child: ElsaPageScaffold(
        title: state.event?.name ?? s.eventStaff,
        onToggleTheme: onToggleTheme,
        body: switch (state.status) {
          CheckInStatus.loading ||
          CheckInStatus.loadingDoor => const ClubListSkeleton(),
          CheckInStatus.failure => ClubState.error(
            title: s.eventDoorError,
            message: s.clubsErrorBody,
            actionLabel: s.retry,
            onAction: () => bloc.add(CheckInStarted(eventId: args.eventId)),
          ),
          CheckInStatus.picking => _Picker(state: state),
          CheckInStatus.door => _Door(state: state),
        },
      ),
    );
  }
}

/// «Elige el evento cuyas entradas vas a validar.»
class _Picker extends StatelessWidget {
  const _Picker({required this.state});

  final EventCheckInState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventCheckInBloc>();
    if (state.events.isEmpty) {
      return ClubState.empty(
        icon: ElsaIcons.calendarDots,
        title: s.eventNoDoorEvents,
        message: s.eventNoDoorEventsBody,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.eventPickDoor, style: context.elsaText.bodySm),
        clubGap,
        for (final e in state.events) ...[
          ElsaMediaListItem(
            key: ValueKey(e.id),
            title: e.name,
            date: s.eventDayTime(eventLocal(e.startsAt)),
            onTap: () => bloc.add(CheckInEventPicked(e)),
          ),
          clubGap,
        ],
      ],
    );
  }
}

class _Door extends StatelessWidget {
  const _Door({required this.state});

  final EventCheckInState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventCheckInBloc>();
    final door = state.door!;
    final t = context.elsaText;
    final result = state.result;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (door.offline) ...[
          ElsaNotice(message: s.eventDoorOffline, kind: ElsaNoticeKind.warning),
          clubGap,
        ],
        Text(s.eventDoorHint, style: t.bodySm),
        const SizedBox(height: ElsaSpace.space2),
        Text(s.eventCheckedIn(door.checkedIn, door.total), style: t.titleMd),
        const SizedBox(height: ElsaSpace.space2),
        ElsaProgressBar(
          value: door.total == 0 ? 0 : door.checkedIn / door.total,
        ),
        clubGap,
        if (result != null) ...[
          _Result(result: result),
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: s.eventReadNext,
            expand: true,
            onPressed: () => bloc.add(const CheckInResultDismissed()),
          ),
        ] else ...[
          ElsaCodePanel(label: s.eventAimCamera),
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: s.eventScan,
            expand: true,
            loading: state.validating,
            onPressed: () => bloc.add(const CheckInScanRequested()),
          ),
        ],
        clubGap,
        Semantics(header: true, child: Text(s.eventNoQr, style: t.titleMd)),
        const SizedBox(height: ElsaSpace.space2),
        ElsaTextField.search(
          semanticLabel: s.eventSearchDoor,
          placeholder: s.eventSearchDoor,
          onChanged: (v) => bloc.add(CheckInQueryChanged(v)),
        ),
        const SizedBox(height: ElsaSpace.space2),
        // La acción va debajo: al lado del nombre no cabe en un teléfono
        // pequeño.
        for (final a in state.matches.take(30))
          Column(
            key: ValueKey(a.ticketId),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElsaAthleteRow(
                name: a.name,
                detail: switch (a.status) {
                  TicketStatus.used when a.usedAt != null =>
                    s.eventEnteredShort(eventLocal(a.usedAt!)),
                  TicketStatus.voided => s.eventCheckInvalid,
                  _ => a.document.isEmpty ? a.email : a.document,
                },
              ),
              if (a.status == TicketStatus.valid)
                Align(
                  alignment: Alignment.centerRight,
                  child: ElsaTextLink(
                    label: s.eventManualCheckIn,
                    onPressed: state.validating
                        ? null
                        : () => bloc.add(CheckInManualRequested(a.ticketId)),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.result});

  final CheckInResult result;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final (label, status) = checkInLabel(s, result.outcome);
    return ElsaCheckInResult(
      label: label,
      status: status,
      title: result.attendee?.name,
      lines: checkInLines(s, result),
    );
  }
}
