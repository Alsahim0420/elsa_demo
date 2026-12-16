import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_viewer.dart';
import '../../domain/services/event_capacity.dart';
import '../../domain/services/event_permissions.dart';
import '../../domain/services/event_rules.dart';
import '../bloc/event_actions/event_actions_bloc.dart';
import '../bloc/event_detail/event_detail_bloc.dart';
import '../widgets/event_actions.dart';
import '../widgets/event_texts.dart';

/// Detalle del evento (EVT-010 y sus variantes): Info y Participantes, el
/// botón según el caso (unirse, pagar, solicitar, lista de espera, salir,
/// cancelado, empezó) y las herramientas del organizador.
class EventPage extends StatelessWidget {
  const EventPage({super.key, required this.args, this.onToggleTheme});

  final EventArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<EventDetailBloc>()..add(EventDetailStarted(args.eventId)),
      ),
      BlocProvider.value(value: sl<EventActionsBloc>()),
    ],
    child: _EventView(onToggleTheme: onToggleTheme),
  );
}

enum _Menu { edit, cancel, manage }

class _EventView extends StatelessWidget {
  const _EventView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  Future<void> _menu(BuildContext context, BuildContext anchor, Event e) async {
    final s = context.strings;
    final now = DateTime.now();
    final choice = await showElsaContextMenu<_Menu>(
      context: context,
      anchor: anchor,
      items: [
        if (EventPermissions.can(e, EventAction.edit, now: now))
          ElsaContextMenuItem(value: _Menu.edit, label: s.eventEdit),
        ElsaContextMenuItem(value: _Menu.manage, label: s.eventManage),
        if (EventPermissions.can(e, EventAction.cancel, now: now))
          ElsaContextMenuItem(value: _Menu.cancel, label: s.eventCancelAction),
      ],
    );
    if (choice == null || !context.mounted) return;
    final nav = Navigator.of(context);
    switch (choice) {
      case _Menu.edit:
        await nav.pushNamed(
          AppRoutes.eventForm,
          arguments: EventFormArgs(eventId: e.id),
        );
      case _Menu.manage:
        await nav.pushNamed(AppRoutes.eventManage, arguments: EventArgs(e.id));
      case _Menu.cancel:
        await confirmCancelEvent(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventDetailBloc>();
    final state = context.watch<EventDetailBloc>().state;
    final e = state.event;
    final ready = state.status == EventDetailStatus.ready && e != null;
    final manage =
        ready &&
        EventPermissions.can(e, EventAction.manage, viewer: state.viewer);
    return ElsaPageScaffold(
      title: ready ? e.name : s.eventTitle,
      scrollable: false,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ready)
            ElsaIconButton(
              icon: ElsaIcons.shareNetwork,
              semanticLabel: s.eventShare,
              onPressed: () => shareEvent(context, e),
            ),
          if (manage)
            Builder(
              builder: (anchor) => ElsaIconButton(
                icon: ElsaIcons.dotsThreeOutline,
                semanticLabel: s.moreOptions,
                onPressed: () => _menu(context, anchor, e),
              ),
            ),
          if (onToggleTheme != null) ElsaThemeToggle(onPressed: onToggleTheme!),
        ],
      ),
      actions: ready ? _actions(context, e, state.viewer) : const [],
      body: switch (state.status) {
        EventDetailStatus.loading => const SingleChildScrollView(
          padding: ElsaPageScaffold.contentPadding,
          child: ClubListSkeleton(),
        ),
        EventDetailStatus.failure => SingleChildScrollView(
          padding: ElsaPageScaffold.contentPadding,
          child: ClubState.error(
            title: s.eventLoadError,
            message: s.clubsErrorBody,
            actionLabel: s.retry,
            onAction: () => bloc.add(EventDetailStarted(state.eventId)),
          ),
        ),
        EventDetailStatus.gone => SingleChildScrollView(
          padding: ElsaPageScaffold.contentPadding,
          child: ClubState.error(title: s.eventGone, message: s.eventGoneBody),
        ),
        EventDetailStatus.ready => _Body(state: state),
      },
    );
  }

  /// El botón de abajo según el caso (EVT-010).
  List<Widget> _actions(BuildContext context, Event e, EventViewer viewer) {
    final s = context.strings;
    final actions = context.read<EventActionsBloc>();
    final now = DateTime.now();
    Widget disabled(String label) =>
        ElsaButton(label: label, expand: true, onPressed: null);
    Widget primary(String label, VoidCallback onPressed) =>
        ElsaButton(label: label, expand: true, onPressed: onPressed);
    final phase = e.phase(now);
    if (phase == EventPhase.cancelled) {
      return [disabled(s.eventCancelledButton)];
    }
    if (phase == EventPhase.finished) {
      return [
        if (EventRules.canRecordActivity(e, now))
          primary(
            s.eventRecordActivity,
            () => actions.add(EventActivityRecorded(e)),
          ),
      ];
    }
    if (phase == EventPhase.live) {
      return [
        if (EventPermissions.can(e, EventAction.checkIn, viewer: viewer))
          primary(
            s.eventValidateEntries,
            () => Navigator.of(context).pushNamed(
              AppRoutes.checkIn,
              arguments: CheckInArgs(eventId: e.id),
            ),
          )
        else
          disabled(s.eventStarted),
      ];
    }
    if (e.isOrganizer) {
      return [
        primary(
          s.eventManage,
          () =>
              Navigator.of(context)
                  .pushNamed(AppRoutes.eventManage, arguments: EventArgs(e.id)),
        ),
      ];
    }
    final leave = ElsaButton(
      label: e.my.status == RegistrationStatus.waitlisted
          ? s.eventLeaveWaitlist
          : s.eventLeave,
      variant: ElsaButtonVariant.secondary,
      expand: true,
      onPressed: () => confirmLeaveEvent(context, e),
    );
    switch (e.my.status) {
      case RegistrationStatus.registered || RegistrationStatus.waitlisted:
        return [leave];
      case RegistrationStatus.requested:
        return [disabled(s.eventRequestSent)];
      case RegistrationStatus.none:
        break;
    }
    if (!EventRules.registrationOpen(e, now)) {
      return [disabled(s.eventRegistrationClosed)];
    }
    if (e.isExternal) {
      return [
        primary(s.eventJoinExternal, () async {
          actions.add(EventLinkRequested(e.externalUrl!));
          await copyEventLink(context, e);
        }),
      ];
    }
    if (e.isPrivate) {
      return [
        primary(s.eventRequestJoin, () => actions.add(EventJoinRequested(e))),
      ];
    }
    final price = e.priceFor(premium: viewer.premium);
    if (e.isFull) {
      return [
        if (price == 0)
          primary(
            s.eventJoinWaitlistButton,
            () => actions.add(EventJoinRequested(e)),
          )
        else
          disabled(s.eventFullButton),
        ElsaButton(
          label: s.eventWriteOrganizer,
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: () => showElsaToast(context, message: s.comingSoon),
        ),
      ];
    }
    Future<void> join() async {
      await joinEvent(context, e, premium: viewer.premium);
    }

    if (!e.isFree) {
      return [
        primary(
          price == 0 ? s.eventJoinFree : s.eventPay(eventPrice(s, price)),
          join,
        ),
      ];
    }
    return [primary(s.eventJoin, join)];
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final EventDetailState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final e = state.event!;
    final now = DateTime.now();
    final c = context.elsaColors;
    final t = context.elsaText;
    final secondary = t.bodySm.copyWith(color: c.textSecondary);
    final bloc = context.read<EventDetailBloc>();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: ElsaPageScaffold.contentPadding.copyWith(bottom: 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: ElsaSpace.space2,
                  runSpacing: ElsaSpace.space2,
                  children: [
                    ElsaBadge(
                      label: eventSportLabel(s, e.sport),
                      status: ElsaStatus.info,
                    ),
                    for (final b in eventBadges(s, e, now))
                      ElsaBadge(label: b.label, status: b.status),
                  ],
                ),
                clubGap,
                Semantics(
                  header: true,
                  child: Text(e.name, style: t.titleSection),
                ),
                const SizedBox(height: ElsaSpace.space1),
                Text(eventWhen(s, e, now), style: secondary),
                if (e.otherZone(now))
                  Text(
                    s.eventZoneTime(e.localStart, e.utcOffsetMinutes),
                    style: secondary,
                  ),
                const SizedBox(height: ElsaSpace.space1),
                Text(
                  s.eventOrganizedBy(e.club?.name ?? e.organizer.name),
                  style: secondary,
                ),
                if (e.cancelled) ...[
                  clubGap,
                  ElsaNotice(
                    message: e.cancelledReason.isEmpty
                        ? s.eventCancelledNotice
                        : s.eventCancelledBecause(e.cancelledReason),
                    kind: ElsaNoticeKind.danger,
                  ),
                ],
                clubGap,
                ElsaSegmented<EventTab>(
                  options: {
                    EventTab.info: s.eventInfo,
                    EventTab.participants: s.eventParticipants,
                  },
                  selected: state.tab,
                  semanticLabel: s.eventSections,
                  onChanged: (x) => bloc.add(EventDetailTabSelected(x)),
                ),
                clubGap,
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: ElsaPageScaffold.contentPadding.copyWith(top: 0),
          sliver: switch (state.tab) {
            EventTab.info => SliverToBoxAdapter(
              child: _Info(event: e, viewer: state.viewer),
            ),
            EventTab.participants => _Participants(state: state),
          },
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.event, required this.viewer});

  final Event event;
  final EventViewer viewer;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final e = event;
    final now = DateTime.now();
    final t = context.elsaText;
    final actions = context.read<EventActionsBloc>();
    final nav = Navigator.of(context);
    final upcoming = !e.isPast(now) && !e.cancelled;
    final raffle = e.raffle;
    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(bottom: ElsaSpace.space2),
      child: Semantics(header: true, child: Text(text, style: t.titleMd)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (e.isExternal && upcoming) ...[
          ElsaNotice(
            message: s.eventExternalNotice(Uri.parse(e.externalUrl!).host),
            kind: ElsaNoticeKind.info,
          ),
          clubGap,
        ],
        if (!e.isFree && e.proDiscount > 0 && upcoming) ...[
          ElsaNotice(
            message: e.proDiscount >= 100
                ? s.eventProFree
                : s.eventProDiscount(e.proDiscount),
            kind: ElsaNoticeKind.success,
          ),
          clubGap,
        ],
        if (e.distanceKm case final km?) ...[
          ElsaFactLine(icon: ElsaIcons.bicycle, text: s.eventDistance(km)),
          const SizedBox(height: ElsaSpace.space2),
        ],
        ElsaFactLine(
          icon: ElsaIcons.mapPin,
          text: e.place.confirmed
              ? [
                  e.place.name,
                  if (e.place.address.isNotEmpty) e.place.address,
                  if (e.place.city.isNotEmpty) e.place.city,
                ].join(', ')
              : s.eventPlacePending,
        ),
        if (e.place.confirmed)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaTextLink(
              label: s.eventDirections,
              onPressed: () => actions.add(EventMapsRequested(e)),
            ),
          ),
        clubGap,
        ElsaActivityPanel.route(label: s.eventRouteMap),
        clubGap,
        ElsaListGroup(
          rows: [
            ElsaListRow(
              label: s.eventCost,
              value: e.isFree
                  ? s.eventFree
                  : (viewer.premium && e.proDiscount > 0
                        ? s.eventPriceWithPro(
                            eventPrice(s, e.price),
                            eventPrice(s, e.proPrice),
                          )
                        : eventPrice(s, e.price)),
            ),
            ElsaListRow(
              label: s.eventDeadline,
              value: s.eventDeadlineValue(
                eventLocal(e.registrationDeadline ?? e.startsAt),
              ),
            ),
          ],
        ),
        if (e.description.isNotEmpty) ...[
          clubGap,
          Text(e.description, style: t.bodySm),
        ],
        if (e.rules.isNotEmpty) ...[
          clubGap,
          title(s.eventRules),
          ElsaRulesList(rules: e.rules),
        ],
        if (e.alliedClubs.isNotEmpty) ...[
          clubGap,
          Text(
            s.eventAllies(e.alliedClubs.map((x) => x.name).join(', ')),
            style: t.bodySm,
          ),
        ],
        if (e.sponsors.isNotEmpty) ...[
          clubGap,
          Text(
            s.eventSponsors(e.sponsors.map((x) => x.name).join(', ')),
            style: t.bodySm,
          ),
        ],
        clubGap,
        ElsaEventCapacity(
          label: eventCapacityLabel(s, e),
          value: e.capacity == null ? null : e.registeredCount / e.capacity!,
        ),
        if (e.waitlistCount > 0) ...[
          const SizedBox(height: ElsaSpace.space1),
          Text(s.eventWaitlistCount(e.waitlistCount), style: t.caption),
        ],
        if (e.attendees.isNotEmpty) ...[
          const SizedBox(height: ElsaSpace.space2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaAvatarStack(
              names: [for (final p in e.attendees) p.name],
              total: e.registeredCount,
            ),
          ),
        ],
        if (e.my.status == RegistrationStatus.waitlisted) ...[
          clubGap,
          ElsaNotice(
            message: s.eventWaitlistPosition(e.my.waitlistPosition),
            kind: ElsaNoticeKind.info,
          ),
        ],
        if (!e.my.isIn && e.my.payment != EventPaymentState.none) ...[
          clubGap,
          ElsaNotice(
            message: e.my.payment == EventPaymentState.pending
                ? s.eventPaymentPendingNotice
                : s.eventPaymentFailedNotice,
            kind: e.my.payment == EventPaymentState.pending
                ? ElsaNoticeKind.info
                : ElsaNoticeKind.danger,
          ),
        ],
        if (raffle != null) ...[clubGap, _Raffle(event: e, raffle: raffle)],
        if (e.my.isRegistered && upcoming) ...[
          clubGap,
          title(s.eventConfirmAttendance),
          ElsaSegmented<EventAttendance>(
            options: {
              EventAttendance.going: s.eventGoing,
              EventAttendance.notGoing: s.eventNotGoing,
            },
            selected: e.my.attendance,
            semanticLabel: s.eventConfirmAttendance,
            onChanged: (v) => actions.add(EventAttendanceSet(e, v)),
          ),
          clubGap,
          Wrap(
            spacing: ElsaSpace.space4,
            children: [
              ElsaTextLink(
                label: s.eventAddCalendar,
                onPressed: () => actions.add(EventCalendarRequested(e)),
              ),
              ElsaTextLink(
                label: s.eventRemindMe,
                onPressed: () => actions.add(EventReminderRequested(e)),
              ),
            ],
          ),
        ],
        if (e.my.ticketId != null && e.qrEntry && upcoming) ...[
          clubGap,
          ElsaNotice(message: s.eventTicketNotice, kind: ElsaNoticeKind.info),
          const SizedBox(height: ElsaSpace.space2),
          ElsaLinkArrow(
            label: s.eventSeeTickets,
            onPressed: () => nav.pushNamed(AppRoutes.tickets),
          ),
        ],
        if (e.isPast(now) && e.my.isRegistered && !e.cancelled) ...[
          clubGap,
          if (e.my.activityRecorded)
            ElsaNotice(
              message: s.eventActivityRecorded,
              kind: ElsaNoticeKind.success,
            ),
          Wrap(
            spacing: ElsaSpace.space4,
            children: [
              ElsaTextLink(
                label: s.eventShareActivity,
                onPressed: () => shareEvent(context, e),
              ),
              if (e.photosUrl case final url?)
                ElsaTextLink(
                  label: s.eventSeePhotos,
                  onPressed: () => actions.add(EventLinkRequested(url)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Sorteo (EVT-010 y 032).
class _Raffle extends StatelessWidget {
  const _Raffle({required this.event, required this.raffle});

  final Event event;
  final EventRaffle raffle;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final r = raffle;
    if (r.done) {
      return ElsaRaffleCard(
        overline: s.eventRaffleFinished,
        title: s.eventRaffleDone,
        message: s.eventRaffleWinners,
        rows: [
          for (final w in r.winners)
            s.eventRaffleWinner(w.position, w.person.name, w.prize),
        ],
        footer: r.seed == null ? null : s.eventRaffleSeed(r.seed!),
        status: ElsaStatus.info,
      );
    }
    final registered = event.my.isRegistered;
    final blocked = !registered ? RaffleBlock.notRegistered : r.block;
    return ElsaRaffleCard(
      overline: s.eventRaffleActive(eventLocal(r.closesAt)),
      title: blocked == null ? s.eventRaffleIn : s.eventRaffleOut,
      message: switch (blocked) {
        null => s.eventRaffleInBody,
        RaffleBlock.womenOnly => s.eventRaffleWomenOnly,
        RaffleBlock.notRegistered => s.eventRaffleJoinToEnter,
      },
      prize: s.eventRafflePrize(r.prize),
      footer: blocked == null
          ? s.eventRaffleChance(r.participants, r.chancePercent)
          : null,
      status: blocked == null ? ElsaStatus.success : ElsaStatus.warning,
    );
  }
}

/// Pestaña «Participantes» (propuesta).
class _Participants extends StatelessWidget {
  const _Participants({required this.state});

  final EventDetailState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final e = state.event!;
    final bloc = context.read<EventDetailBloc>();
    if (!EventPermissions.can(e, EventAction.viewParticipants)) {
      return SliverToBoxAdapter(
        child: ElsaNotice(
          message: s.eventParticipantsPrivate,
          kind: ElsaNoticeKind.info,
        ),
      );
    }
    final organizer = EventPermissions.can(
      e,
      EventAction.manage,
      viewer: state.viewer,
    );
    return switch (state.participantsStatus) {
      EventSectionStatus.idle || EventSectionStatus.loading =>
        const SliverToBoxAdapter(child: ClubListSkeleton()),
      EventSectionStatus.failure => SliverToBoxAdapter(
        child: ClubState.error(
          title: s.eventParticipantsError,
          message: s.clubsErrorBody,
          actionLabel: s.retry,
          onAction: () => bloc.add(const EventParticipantsRetried()),
        ),
      ),
      EventSectionStatus.ready when state.participants.isEmpty =>
        SliverToBoxAdapter(
          child: ClubState.empty(
            title: s.eventNoParticipants,
            message: s.eventNoParticipantsBody,
          ),
        ),
      EventSectionStatus.ready => SliverList.list(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: ElsaSpace.space2),
            child: Text(
              eventCapacityLabel(s, e),
              style: context.elsaText.bodySmMedium,
            ),
          ),
          for (final p in state.participants)
            ElsaAthleteRow(
              key: ValueKey(p.id),
              name: p.name,
              detail: '',
              action: organizer && !e.isPast(DateTime.now())
                  ? ElsaIconButton(
                      icon: ElsaIcons.x,
                      size: ElsaSize.iconSm,
                      semanticLabel: s.eventRemoveTitle(p.name),
                      onPressed: () =>
                          confirmRemoveAttendee(context, e, p.id, p.name),
                    )
                  : null,
            ),
          ClubListEnd(
            cursor: state.cursor,
            more: state.more,
            onMore: () => bloc.add(const EventParticipantsMoreRequested()),
          ),
          if (EventCapacity.spotsLeft(e) case final left? when left > 0)
            Text(s.eventSpotsLeft(left), style: context.elsaText.caption),
        ],
      ),
    };
  }
}
