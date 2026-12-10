import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/race_route.dart';
import '../../domain/validators/goal_validators.dart';
import '../bloc/race_plan_setup/race_plan_setup_bloc.dart';
import '../widgets/goals_page_scaffold.dart';
import '../widgets/goals_texts.dart';
import '../widgets/route_profile_view.dart';
import 'own_race_page.dart';

/// `OBJ-018 · Datos del plan de carrera`: recorrido, «Subir GPX», peso y
/// «Generar mi plan» → «Generando tu plan» → plan de carrera.
class RacePlanSetupPage extends StatelessWidget {
  const RacePlanSetupPage({super.key, required this.args, this.onToggleTheme});

  final RacePlanArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<RacePlanSetupBloc>()..add(RacePlanSetupStarted(args.goalId)),
    child: _SetupView(onToggleTheme: onToggleTheme),
  );
}

class _SetupView extends StatelessWidget {
  const _SetupView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<RacePlanSetupBloc>();
    return BlocConsumer<RacePlanSetupBloc, RacePlanSetupState>(
      listenWhen: (a, b) => b.status == RacePlanSetupStatus.generated,
      listener: (context, state) => Navigator.of(context).pushReplacementNamed(
        AppRoutes.racePlan,
        arguments: RacePlanArgs(state.goalId),
      ),
      builder: (context, state) => GoalsPageScaffold(
        title: state.goal?.name ?? s.racePlanTitle,
        onToggleTheme: onToggleTheme,
        body: switch (state.status) {
          RacePlanSetupStatus.loading => const GoalsLoadingView(),
          RacePlanSetupStatus.failure => GoalsErrorView(
            message: s.goalFailure(state.failure) ?? s.goalsLoadFailed,
            onRetry: () => bloc.add(RacePlanSetupStarted(state.goalId)),
          ),
          RacePlanSetupStatus.generating ||
          RacePlanSetupStatus.generated => const GeneratingPlanView(),
          RacePlanSetupStatus.ready => _SetupForm(state: state),
        },
        actions: [
          if (state.status == RacePlanSetupStatus.ready)
            ElsaButton(
              label: s.generateMyPlan,
              expand: true,
              onPressed: () => bloc.add(const RacePlanSetupSubmitted()),
            ),
        ],
      ),
    );
  }
}

class _SetupForm extends StatelessWidget {
  const _SetupForm({required this.state});

  final RacePlanSetupState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<RacePlanSetupBloc>();
    final goal = state.goal!;
    final route = state.route;
    final failure = s.goalFailure(state.failure);
    final gpxFailure = s.goalFailure(state.gpxFailure);
    final routeName = state.gpx != null
        ? s.routeUploaded
        : goal.hasGpx
        ? s.routeCatalogGpx
        : s.routeCatalogPattern;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GoalsOverline(s.racePlanOverline),
        const SizedBox(height: ElsaSpace.space2),
        Semantics(header: true, child: Text(goal.name, style: t.titleSection)),
        const SizedBox(height: ElsaSpace.space4),
        ElsaListGroup(
          rows: [ElsaListRow(label: s.routeLabel, value: routeName)],
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (route == null)
          Text(s.noGpxMessage, style: t.bodySm.copyWith(color: c.textSecondary))
        else ...[
          if (state.gpx?.source == GpxSource.activity) ...[
            ElsaNotice(kind: ElsaNoticeKind.info, message: s.gpxFromActivity),
            const SizedBox(height: ElsaSpace.space4),
          ],
          RouteProfileView(route: route),
        ],
        const SizedBox(height: ElsaSpace.space3),
        ElsaButton(
          label: s.uploadGpx,
          variant: ElsaButtonVariant.outlineBrand,
          expand: true,
          onPressed: () => bloc.add(const RacePlanSetupGpxRequested()),
        ),
        if (gpxFailure != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaNotice(kind: ElsaNoticeKind.danger, message: gpxFailure),
        ],
        const SizedBox(height: ElsaSpace.space6),
        GoalsSectionTitle(s.yourData),
        const SizedBox(height: ElsaSpace.space3),
        ElsaRulerPicker(
          label: s.weightKgLabel,
          unit: s.unitKg,
          value: state.weightKg,
          min: GoalValidators.minWeightKg,
          max: GoalValidators.maxWeightKg,
          initialValue: GoalValidators.defaultWeightKg,
          step: 0.5,
          decimals:
              state.weightKg != null &&
                  state.weightKg != state.weightKg!.roundToDouble()
              ? 1
              : 0,
          hint: s.rulerHint,
          decreaseLabel: s.pickerDecrease,
          increaseLabel: s.pickerIncrease,
          errorText: s.goalError(state.weightError),
          onChanged: (kg) => bloc.add(RacePlanSetupWeightChanged(kg)),
        ),
        if (failure != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaNotice(kind: ElsaNoticeKind.danger, message: failure),
        ],
      ],
    );
  }
}
