import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/own_race.dart';
import '../../domain/entities/race_route.dart';
import '../bloc/own_race/own_race_bloc.dart';
import '../widgets/goals_page_scaffold.dart';
import '../widgets/goals_texts.dart';
import '../widgets/race_date_picker.dart';
import '../widgets/route_profile_view.dart';

/// `OBJ-017/012 · Mi propia carrera`: formulario, rutas propuestas o GPX,
/// «Generando tu plan» y el evento guardado en la semana.
class OwnRacePage extends StatelessWidget {
  const OwnRacePage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<OwnRaceBloc>(),
    child: _OwnRaceView(onToggleTheme: onToggleTheme),
  );
}

class _OwnRaceView extends StatelessWidget {
  const _OwnRaceView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<OwnRaceBloc>();
    final state = context.watch<OwnRaceBloc>().state;
    final saved = state.saved;

    return GoalsPageScaffold(
      title: s.ownRace,
      onToggleTheme: onToggleTheme,
      body: switch (state.status) {
        OwnRaceStatus.editing => const _OwnRaceForm(),
        OwnRaceStatus.generating => const GeneratingPlanView(),
        OwnRaceStatus.saved => _SavedRaceView(race: saved!),
      },
      actions: switch (state.status) {
        OwnRaceStatus.editing => [
          ElsaButton(
            label: s.save,
            expand: true,
            onPressed: state.isUnsupported
                ? null
                : () => bloc.add(const OwnRaceSubmitted()),
          ),
        ],
        OwnRaceStatus.generating => const [],
        OwnRaceStatus.saved => [
          ElsaButton(
            label: s.seeMyRacePlan,
            expand: true,
            onPressed: () => Navigator.of(context).pushReplacementNamed(
              AppRoutes.racePlan,
              arguments: RacePlanArgs(saved!.goal.id),
            ),
          ),
        ],
      },
    );
  }
}

/// «Generando tu plan» con dos filas esqueleto.
class GeneratingPlanView extends StatelessWidget {
  const GeneratingPlanView({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.strings.generatingPlan, style: context.elsaText.titleMd),
        const SizedBox(height: ElsaSpace.space4),
        const ElsaSkeletonListItem(),
        const SizedBox(height: ElsaSpace.space4),
        const ElsaSkeletonListItem(),
      ],
    ),
  );
}

class _OwnRaceForm extends StatefulWidget {
  const _OwnRaceForm();

  @override
  State<_OwnRaceForm> createState() => _OwnRaceFormState();
}

class _OwnRaceFormState extends State<_OwnRaceForm> {
  late final OwnRaceState _initial = context.read<OwnRaceBloc>().state;
  late final _name = TextEditingController(text: _initial.name);
  late final _distance = TextEditingController(text: _initial.distance);
  late final _time = TextEditingController(text: _initial.startTime);
  late final _elevation = TextEditingController(text: _initial.elevation);

  @override
  void dispose() {
    _name.dispose();
    _distance.dispose();
    _time.dispose();
    _elevation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<OwnRaceBloc>();
    final state = context.watch<OwnRaceBloc>().state;
    final failure = s.goalFailure(state.failure);
    final gpxFailure = s.goalFailure(state.gpxFailure);
    final gpx = state.gpx;

    return BlocListener<OwnRaceBloc, OwnRaceState>(
      // Elegir una ruta o un GPX llena la distancia.
      listenWhen: (a, b) => a.distance != b.distance,
      listener: (_, st) {
        if (_distance.text != st.distance) _distance.text = st.distance;
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaTextField(
            label: s.raceNameLabel,
            placeholder: s.raceNamePlaceholder,
            controller: _name,
            errorText: s.goalError(state.errorOf(OwnRaceField.name)),
            onChanged: (v) => bloc.add(OwnRaceNameChanged(v)),
          ),
          const SizedBox(height: ElsaSpace.space4),
          RaceDatePicker(
            value: state.date,
            today: state.today,
            errorText: s.goalError(state.errorOf(OwnRaceField.date)),
            onChanged: (d) => bloc.add(OwnRaceDateChanged(d)),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaSegmented<GoalSport>(
            semanticLabel: s.sportLabel,
            options: s.goalSportOptions,
            selected: state.sport,
            onChanged: (v) => bloc.add(OwnRaceSportChanged(v)),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaTextField(
            label: s.distanceKmLabel,
            placeholder: s.distancePlaceholder,
            controller: _distance,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: s.goalError(state.errorOf(OwnRaceField.distance)),
            onChanged: (v) => bloc.add(OwnRaceDistanceChanged(v)),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaTimeField(
            label: s.startTimeLabel,
            controller: _time,
            errorText: s.goalError(state.errorOf(OwnRaceField.startTime)),
            onChanged: (v) => bloc.add(OwnRaceStartTimeChanged(v)),
          ),
          const SizedBox(height: ElsaSpace.space6),
          ElsaButton(
            label: s.searchRoute,
            variant: ElsaButtonVariant.outlineNeutral,
            expand: true,
            loading: state.isSearching,
            onPressed: state.isSearching
                ? null
                : () => bloc.add(const OwnRaceRouteSearchRequested()),
          ),
          const SizedBox(height: ElsaSpace.space2),
          ElsaButton(
            label: s.addGpx,
            variant: ElsaButtonVariant.outlineBrand,
            expand: true,
            onPressed: () => bloc.add(const OwnRaceGpxRequested()),
          ),
          ..._routeSection(context, state),
          if (gpx != null) ...[
            const SizedBox(height: ElsaSpace.space4),
            if (gpx.source == GpxSource.activity) ...[
              ElsaNotice(kind: ElsaNoticeKind.info, message: s.gpxFromActivity),
              const SizedBox(height: ElsaSpace.space4),
            ],
            RouteProfileView(route: gpx.route),
          ],
          if (gpxFailure != null) ...[
            const SizedBox(height: ElsaSpace.space4),
            ElsaNotice(kind: ElsaNoticeKind.danger, message: gpxFailure),
          ],
          if (failure != null) ...[
            const SizedBox(height: ElsaSpace.space4),
            ElsaNotice(kind: ElsaNoticeKind.danger, message: failure),
          ],
        ],
      ),
    );
  }

  List<Widget> _routeSection(BuildContext context, OwnRaceState state) {
    final s = context.strings;
    final bloc = context.read<OwnRaceBloc>();
    return switch (state.routeSearch) {
      RouteSearchStatus.idle || RouteSearchStatus.searching => const [],
      RouteSearchStatus.unsupported => [
        const SizedBox(height: ElsaSpace.space4),
        ElsaNotice(kind: ElsaNoticeKind.warning, message: s.unsupportedFormat),
      ],
      RouteSearchStatus.notFound => [
        const SizedBox(height: ElsaSpace.space4),
        ElsaNotice(kind: ElsaNoticeKind.warning, message: s.raceNotFound),
        if (state.asksElevation) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaTextField(
            label: s.elevationLabel,
            controller: _elevation,
            keyboardType: TextInputType.number,
            errorText: s.goalError(state.errorOf(OwnRaceField.elevation)),
            onChanged: (v) => bloc.add(OwnRaceElevationChanged(v)),
          ),
        ],
      ],
      RouteSearchStatus.found => [
        const SizedBox(height: ElsaSpace.space6),
        GoalsSectionTitle(s.proposedRoutes),
        const SizedBox(height: ElsaSpace.space3),
        for (final route in state.routes) ...[
          ElsaSelectableCard(
            title: route.name,
            body: s.routeSummaryOf(route),
            selected: identical(state.route, route),
            onTap: () => bloc.add(OwnRaceRouteSelected(route)),
          ),
          const SizedBox(height: ElsaSpace.space2),
        ],
        if (state.route != null && state.gpx?.route != state.route) ...[
          const SizedBox(height: ElsaSpace.space2),
          RouteProfileView(route: state.route!),
        ],
      ],
    };
  }
}

/// Evento guardado: aviso, «Tu semana», el evento y cuándo se abre el plan.
class _SavedRaceView extends StatelessWidget {
  const _SavedRaceView({required this.race});

  final SavedRace race;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final days = s.weekdayShort;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaNotice(kind: ElsaNoticeKind.success, message: s.raceSaved),
        const SizedBox(height: ElsaSpace.space4),
        ElsaWeekTracker(
          title: s.weekTitle,
          total: s.hours(race.weekTotal),
          days: [
            for (var i = 0; i < race.weekHours.length; i++)
              ElsaWeekDay(
                label: days[i],
                value: s.hoursShort(race.weekHours[i]),
              ),
          ],
        ),
        const SizedBox(height: ElsaSpace.space6),
        GoalsSectionTitle(s.eventInWeek),
        const SizedBox(height: ElsaSpace.space3),
        ElsaMediaListItem(
          title: race.goal.name,
          date: s.eventDate(
            race.goal.date,
            race.startTime.hour,
            race.startTime.minute,
          ),
        ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaNotice(
          kind: ElsaNoticeKind.info,
          message: s.planOpensOn(race.planOpensOn),
        ),
      ],
    );
  }
}
