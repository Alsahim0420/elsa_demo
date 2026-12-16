import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../domain/entities/event_ticket.dart';
import '../bloc/tickets/tickets_bloc.dart';
import '../widgets/event_actions.dart';
import '../widgets/event_texts.dart';

/// «Mis QRs» (EVT-024): vigentes e historial.
class TicketsPage extends StatelessWidget {
  const TicketsPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<TicketsBloc>()..add(const TicketsStarted()),
    child: _TicketsView(onToggleTheme: onToggleTheme),
  );
}

class _TicketsView extends StatelessWidget {
  const _TicketsView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<TicketsBloc>();
    final state = context.watch<TicketsBloc>().state;
    final list = state.tab == TicketsTab.current
        ? state.current
        : state.history;
    return ElsaPageScaffold(
      title: s.eventTickets,
      onToggleTheme: onToggleTheme,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaSegmented<TicketsTab>(
            options: {
              TicketsTab.current: s.eventTicketsCurrent(state.current.length),
              TicketsTab.history: s.eventTicketsHistory,
            },
            selected: state.tab,
            semanticLabel: s.eventTickets,
            onChanged: (x) => bloc.add(TicketsTabSelected(x)),
          ),
          clubGap,
          ...switch (state.status) {
            TicketsStatus.loading => [const ClubListSkeleton()],
            TicketsStatus.failure => [
              ClubState.error(
                title: s.eventTicketsError,
                message: s.eventTicketsOffline,
                actionLabel: s.retry,
                onAction: () => bloc.add(const TicketsStarted()),
              ),
            ],
            TicketsStatus.ready when list.isEmpty => [
              ClubState.empty(
                icon: ElsaIcons.calendarDots,
                title: state.tab == TicketsTab.current
                    ? s.eventNoTickets
                    : s.eventNoHistory,
                message: s.eventNoTicketsBody,
                actionLabel: s.eventDiscoverAction,
                onAction: () =>
                    Navigator.of(context).pushNamed(AppRoutes.events),
              ),
            ],
            TicketsStatus.ready => [
              if (state.offline && state.tab == TicketsTab.current) ...[
                ElsaNotice(
                  message: s.eventTicketsOffline,
                  kind: ElsaNoticeKind.info,
                ),
                clubGap,
              ],
              for (final t in list) ...[_TicketRow(ticket: t), clubGap],
            ],
          },
        ],
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({required this.ticket});

  final EventTicket ticket;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = ticket;
    final current = t.status == TicketStatus.valid;
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      onTap: current
          ? () =>
                Navigator.of(context)
                    .pushNamed(AppRoutes.ticket, arguments: TicketArgs(t))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!current) ...[
            ElsaBadge(
              label: t.status == TicketStatus.used
                  ? s.eventTicketUsed
                  : s.eventTicketVoid,
              status: t.status == TicketStatus.used
                  ? ElsaStatus.info
                  : ElsaStatus.danger,
            ),
            const SizedBox(height: ElsaSpace.space2),
          ],
          Text(t.eventName, style: context.elsaText.titleMd),
          const SizedBox(height: ElsaSpace.space1),
          Text(
            switch (t.status) {
              TicketStatus.used when t.usedAt != null => s.eventTicketUsedOn(
                eventLocal(t.usedAt!),
              ),
              TicketStatus.voided when t.eventCancelled =>
                s.eventTicketCancelled,
              _ => ticketDetail(s, t),
            },
            style: context.elsaText.bodySm.copyWith(
              color: context.elsaColors.textSecondary,
            ),
          ),
          if (current) ...[
            const SizedBox(height: ElsaSpace.space2),
            ElsaLinkArrow(
              label: s.eventShowQr,
              onPressed: () =>
                  Navigator.of(context)
                      .pushNamed(AppRoutes.ticket, arguments: TicketArgs(t)),
            ),
          ],
        ],
      ),
    );
  }
}

/// La entrada a pantalla completa (EVT-025).
class TicketPage extends StatelessWidget {
  const TicketPage({super.key, required this.args});

  final TicketArgs args;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = args.ticket;
    return ElsaPageScaffold(
      title: s.eventTicketTitle,
      actions: [
        ElsaButton(
          label: s.close,
          variant: ElsaButtonVariant.secondary,
          expand: true,
          onPressed: Navigator.of(context).pop,
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.eventName,
            textAlign: TextAlign.center,
            style: context.elsaText.titleSection,
          ),
          const SizedBox(height: ElsaSpace.space1),
          Text(
            s.eventDayTime(eventLocal(t.startsAt)),
            textAlign: TextAlign.center,
            style: context.elsaText.bodySm,
          ),
          clubGap,
          Semantics(
            label: s.eventTicketQrLabel(t.code),
            child: ElsaCodePanel(label: t.code),
          ),
          clubGap,
          Text(
            s.eventShowAtDoor,
            textAlign: TextAlign.center,
            style: context.elsaText.bodySm.copyWith(
              color: context.elsaColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
