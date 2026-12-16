import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error/result.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../domain/entities/event_query.dart';
import '../../domain/usecases/device_actions.dart';
import '../bloc/events/events_bloc.dart';
import '../widgets/event_rows.dart';
import '../widgets/event_sheets.dart';
import '../widgets/event_texts.dart';

/// Lista de eventos (EVT-002 y 003) con «Mis eventos | Descubrir»: va en
/// Comunidad · Eventos y en `/eventos`. [past]: «Eventos pasados», sin
/// pestañas ni filtros.
class EventsView extends StatefulWidget {
  const EventsView({super.key, this.past = false});

  final bool past;

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh(EventsBloc bloc) {
    final done = bloc.stream
        .firstWhere((s) => s.refreshing)
        .then((_) => bloc.stream.firstWhere((s) => !s.refreshing));
    bloc.add(const EventsRefreshed());
    return done;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventsBloc>();
    final state = context.watch<EventsBloc>().state;
    final f = state.filter;
    final now = DateTime.now();
    final items = state.visible(now);
    final groups = eventsByMonth(items);
    void apply(EventFilter x) => bloc.add(EventsFilterChanged(x));

    return BlocListener<EventsBloc, EventsState>(
      listenWhen: (a, b) => a.refreshFailedId != b.refreshFailedId,
      listener: (context, _) => showElsaToast(
        context,
        message: s.feedRefreshFailed,
        status: ElsaStatus.danger,
      ),
      child: ElsaRefresh(
        onRefresh: () => _refresh(bloc),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            if (!widget.past)
              SliverPadding(
                padding: ElsaPageScaffold.contentPadding.copyWith(bottom: 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElsaSegmented<EventScope>(
                        options: {
                          EventScope.mine:
                              f.scope == EventScope.mine &&
                                  state.status == EventsStatus.ready
                              ? s.eventMineCount(state.total)
                              : s.eventMine,
                          EventScope.discover: s.eventDiscover,
                        },
                        selected: f.scope,
                        semanticLabel: s.eventTabs,
                        onChanged: (x) {
                          _search.clear();
                          apply(EventFilter(scope: x, sort: f.sort));
                        },
                      ),
                      clubGap,
                      ElsaButton(
                        label: s.eventCreate,
                        variant: ElsaButtonVariant.secondary,
                        icon: ElsaIcons.plus,
                        expand: true,
                        onPressed: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.eventForm),
                      ),
                      clubGap,
                      ElsaTextField.search(
                        controller: _search,
                        semanticLabel: s.eventSearch,
                        placeholder: s.eventSearch,
                        onChanged: (v) {
                          if (v.isEmpty && f.text.isNotEmpty) {
                            apply(f.copyWith(text: ''));
                          }
                        },
                        onSubmitted: (v) => apply(f.copyWith(text: v)),
                      ),
                    ],
                  ),
                ),
              ),
            if (!widget.past) SliverToBoxAdapter(child: _Filters(state: state)),
            SliverPadding(
              padding: ElsaPageScaffold.contentPadding,
              sliver: switch (state.status) {
                EventsStatus.loading => const SliverToBoxAdapter(
                  child: ClubListSkeleton(),
                ),
                EventsStatus.failure => SliverToBoxAdapter(
                  child: ClubState.error(
                    title: s.eventListError,
                    message: s.clubsErrorBody,
                    actionLabel: s.retry,
                    onAction: () => bloc.add(const EventsStarted()),
                  ),
                ),
                EventsStatus.ready when items.isEmpty && state.cursor == null =>
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Empty(filter: f, past: widget.past),
                        if (f.scope == EventScope.mine) ...[
                          clubGap,
                          const _PastLink(),
                        ],
                      ],
                    ),
                  ),
                EventsStatus.ready => SliverList.list(
                  children: [
                    for (final (month, events) in groups) ...[
                      ElsaMonthHeader(
                        label: eventMonth(s, month, events.length),
                      ),
                      for (final e in events)
                        Padding(
                          key: ValueKey(e.id),
                          padding: const EdgeInsets.only(
                            bottom: ElsaSpace.space3,
                          ),
                          child: EventCard(event: e, now: now),
                        ),
                    ],
                    ClubListEnd(
                      cursor: state.cursor,
                      more: state.more,
                      onMore: () => bloc.add(const EventsMoreRequested()),
                    ),
                    if (f.scope == EventScope.mine && state.cursor == null)
                      const _PastLink(),
                  ],
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PastLink extends StatelessWidget {
  const _PastLink();

  @override
  Widget build(BuildContext context) => Align(
    child: ElsaLinkArrow(
      label: context.strings.eventSeePast,
      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.pastEvents),
    ),
  );
}

/// Chips Deporte, Ubicación, Fecha y Ordenar; debajo, «4 eventos · Más
/// próximo» y «Limpiar todo».
class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final EventsState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventsBloc>();
    final f = state.filter;
    void apply(EventFilter x) => bloc.add(EventsFilterChanged(x));

    Future<void> sport() async {
      final v = await pickEventSports(
        context,
        selected: f.sports,
        counts: state.sportCounts,
      );
      if (v != null) apply(f.copyWith(sports: v));
    }

    Future<void> city() async {
      final v = await pickEventCities(
        context,
        selected: f.cities,
        cities: state.cities,
        onNearby: () async {
          final r = await sl<FindNearbyCity>()(const NoParams());
          if (!context.mounted) return;
          switch (r) {
            case Ok(:final value):
              apply(f.copyWith(cities: {value}));
            case Err():
              showElsaToast(context, message: s.comingSoon);
          }
        },
      );
      if (v != null) apply(f.copyWith(cities: v));
    }

    Future<void> date() async {
      final v = await pickEventDates(context, from: f.from, to: f.to);
      if (v != null) apply(f.copyWith(from: () => v.from, to: () => v.to));
    }

    Future<void> sort() async {
      final v = await pickEventSort(context, f.sort);
      if (v != null && v != f.sort) apply(f.copyWith(sort: v));
    }

    final chips = [
      ElsaChip(
        label: f.sports.length == 1
            ? eventSportLabel(s, f.sports.single)
            : s.challengeFilterCount(s.eventSport, f.sports.length),
        selected: f.sports.isNotEmpty,
        onSelected: (_) => sport(),
      ),
      ElsaChip(
        label: f.cities.length == 1
            ? f.cities.single
            : s.challengeFilterCount(s.eventLocation, f.cities.length),
        selected: f.cities.isNotEmpty,
        onSelected: (_) => city(),
      ),
      ElsaChip(
        label: f.from == null && f.to == null
            ? s.eventDateFilter
            : s.eventDateRange(f.from, f.to),
        selected: f.from != null || f.to != null,
        onSelected: (_) => date(),
      ),
      ElsaChip(
        label: s.eventSort,
        selected: f.sort != EventSort.soonest,
        onSelected: (_) => sort(),
      ),
    ];

    return Semantics(
      container: true,
      label: s.eventFilters,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: ElsaSpace.space4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
            child: Row(
              children: [
                for (final (i, chip) in chips.indexed) ...[
                  if (i > 0) const SizedBox(width: ElsaSpace.space2),
                  chip,
                ],
              ],
            ),
          ),
          if (state.status == EventsStatus.ready)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ElsaSpace.space4,
                ElsaSpace.space3,
                ElsaSpace.space4,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.eventCountSorted(
                        state.total,
                        f.sort == EventSort.soonest
                            ? s.eventSoonest
                            : s.eventPopular,
                      ),
                      style: context.elsaText.bodySm.copyWith(
                        color: context.elsaColors.textSecondary,
                      ),
                    ),
                  ),
                  if (f.isActive)
                    ElsaTextLink(
                      label: s.eventClearAll,
                      onPressed: () => apply(f.cleared()),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Vacío por filtros (EVT-002), sin eventos míos, sin pasados o sin eventos.
class _Empty extends StatelessWidget {
  const _Empty({required this.filter, required this.past});

  final EventFilter filter;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventsBloc>();
    final f = filter;
    final (title, body, action, next) = f.isActive
        ? (
            s.eventEmptyFilters,
            s.eventEmptyFiltersBody,
            s.challengeClearFilters,
            f.cleared(),
          )
        : past
        ? (s.eventEmptyPast, s.eventEmptyPastBody, null, f)
        : f.scope == EventScope.mine
        ? (
            s.eventEmptyMine,
            s.eventEmptyMineBody,
            s.eventDiscoverAction,
            EventFilter(sort: f.sort),
          )
        : (s.eventEmpty, s.eventEmptyBody, null, f);
    return ClubState.empty(
      icon: ElsaIcons.calendarDots,
      title: title,
      message: body,
      actionLabel: action,
      onAction: () => bloc.add(EventsFilterChanged(next)),
    );
  }
}
