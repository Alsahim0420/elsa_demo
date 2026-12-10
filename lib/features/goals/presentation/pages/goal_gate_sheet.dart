import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/goal.dart';
import '../bloc/goal_gate/goal_gate_bloc.dart';
import '../widgets/goals_texts.dart';
import '../widgets/race_date_picker.dart';
import '../widgets/route_profile_view.dart';

/// Abre `OBJ-006 · Puerta del objetivo`. Al elegir (o crear) un objetivo
/// se cierra y abre su detalle.
Future<void> showGoalGate(BuildContext context) async {
  final nav = Navigator.of(context);
  final goalId = await showElsaModal<String>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => sl<GoalGateBloc>()..add(const GoalGateStarted()),
      child: const GoalGateSheet(),
    ),
  );
  if (goalId != null) {
    await nav.pushNamed(AppRoutes.goal, arguments: GoalArgs(goalId));
  }
}

class GoalGateSheet extends StatelessWidget {
  const GoalGateSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<GoalGateBloc, GoalGateState>(
      listenWhen: (a, b) => a.chosen == null && b.chosen != null,
      listener: (context, state) => Navigator.of(context).pop(state.chosen!.id),
      child: Builder(
        builder: (context) {
          final view = context.select((GoalGateBloc b) => b.state.view);
          return view == GoalGateView.search
              ? const _SearchPage()
              : const _CreatePage();
        },
      ),
    );
  }
}

class _SearchPage extends StatefulWidget {
  const _SearchPage();

  @override
  State<_SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<_SearchPage> {
  late final _query = TextEditingController(
    text: context.read<GoalGateBloc>().state.query,
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<GoalGateBloc>();
    final state = context.watch<GoalGateBloc>().state;
    final failure = s.goalFailure(state.failure);

    return ElsaModal(
      title: s.goalGateTitle,
      closeLabel: s.close,
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaTextField.search(
            controller: _query,
            placeholder: s.goalSearchPlaceholder,
            semanticLabel: s.goalSearchPlaceholder,
            onChanged: (q) => bloc.add(GoalGateQueryChanged(q)),
          ),
          if (failure != null) ...[
            const SizedBox(height: ElsaSpace.space4),
            ElsaNotice(
              kind: state.alreadyInCatalog
                  ? ElsaNoticeKind.warning
                  : ElsaNoticeKind.danger,
              message: failure,
            ),
          ],
          const SizedBox(height: ElsaSpace.space4),
          if (state.isLoading && state.results.isEmpty)
            const ElsaSkeletonListItem()
          else if (state.noResults) ...[
            Text(
              s.goalNoResults,
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: ElsaSpace.space3),
            ElsaButton(
              label: s.goalCreate(state.query.trim()),
              variant: ElsaButtonVariant.outlineBrand,
              expand: true,
              onPressed: () => bloc.add(const GoalGateCreateRequested()),
            ),
          ] else
            for (final goal in state.results) ...[
              if (goal != state.results.first)
                const SizedBox(height: ElsaSpace.space2),
              ElsaSelectableCard(
                title: goal.name,
                body: s.goalCardBody(s.dayMonth(goal.date), s.distanceOf(goal)),
                selected: state.selected?.id == goal.id,
                onTap: () => bloc.add(GoalGateGoalSelected(goal)),
              ),
            ],
        ],
      ),
      actions: [
        ElsaButton(
          label: s.continueLabel,
          expand: true,
          onPressed: state.selected == null
              ? null
              : () => bloc.add(const GoalGateContinuePressed()),
        ),
      ],
    );
  }
}

class _CreatePage extends StatefulWidget {
  const _CreatePage();

  @override
  State<_CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<_CreatePage> {
  late final GoalGateState _initial = context.read<GoalGateBloc>().state;
  late final _name = TextEditingController(text: _initial.name);
  late final _distance = TextEditingController(text: _initial.distance);
  late final _city = TextEditingController(text: _initial.city);

  @override
  void dispose() {
    _name.dispose();
    _distance.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<GoalGateBloc>();
    final state = context.watch<GoalGateBloc>().state;
    final failure = s.goalFailure(state.failure);
    final gpxFailure = s.goalFailure(state.gpxFailure);

    return ElsaModal(
      overline: s.newGoalOverline,
      title: s.newGoalTitle(_initial.name),
      closeLabel: s.close,
      backLabel: s.back,
      onBack: () => bloc.add(const GoalGateBackToList()),
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.similar.isNotEmpty) ...[
            Text(s.similarTitle, style: t.titleMd),
            const SizedBox(height: ElsaSpace.space1),
            Text(
              s.similarMessage,
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: ElsaSpace.space3),
            for (final goal in state.similar) ...[
              _SimilarGoal(
                goal: goal,
                onTap: () => bloc.add(GoalGateSuggestionChosen(goal)),
              ),
              const SizedBox(height: ElsaSpace.space2),
            ],
            const SizedBox(height: ElsaSpace.space4),
          ],
          ElsaTextField(
            label: s.goalNameLabel,
            controller: _name,
            errorText: s.goalError(state.errorOf(NewGoalField.name)),
            onChanged: (v) => bloc.add(GoalGateNameChanged(v)),
          ),
          const SizedBox(height: ElsaSpace.space4),
          RaceDatePicker(
            value: state.date,
            today: state.today,
            errorText: s.goalError(state.errorOf(NewGoalField.date)),
            onChanged: (d) => bloc.add(GoalGateDateChanged(d)),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaTextField(
            label: s.distanceKmLabel,
            placeholder: s.distancePlaceholder,
            controller: _distance,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: s.goalError(state.errorOf(NewGoalField.distance)),
            onChanged: (v) => bloc.add(GoalGateDistanceChanged(v)),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaTextField(
            label: s.cityLabel,
            placeholder: s.cityPlaceholder,
            controller: _city,
            errorText: s.goalError(state.errorOf(NewGoalField.city)),
            onChanged: (v) => bloc.add(GoalGateCityChanged(v)),
          ),
          if (state.route != null) ...[
            const SizedBox(height: ElsaSpace.space4),
            RouteProfileView(route: state.route!),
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
      actions: [
        ElsaButton(
          label: s.addGpx,
          variant: ElsaButtonVariant.outlineBrand,
          expand: true,
          onPressed: state.isCreating
              ? null
              : () => bloc.add(const GoalGateGpxRequested()),
        ),
        ElsaButton(
          label: s.createAndChoose,
          expand: true,
          loading: state.isCreating,
          onPressed: state.isCreating
              ? null
              : () => bloc.add(const GoalGateCreateSubmitted()),
        ),
        ElsaButton(
          label: s.backToList,
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: () => bloc.add(const GoalGateBackToList()),
        ),
      ],
    );
  }
}

/// Sugerencia: nombre con el año y la insignia Oficial / Propuesta.
class _SimilarGoal extends StatelessWidget {
  const _SimilarGoal({required this.goal, required this.onTap});

  final Goal goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ElsaCard(
      onTap: onTap,
      semanticLabel: '${goal.name} ${goal.date.year}, ${s.originBadge(goal)}',
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${goal.name} ${goal.date.year}',
              style: context.elsaText.bodySmMedium,
            ),
          ),
          const SizedBox(width: ElsaSpace.space2),
          ElsaBadge(
            label: s.originBadge(goal),
            status: goal.origin == GoalOrigin.official
                ? ElsaStatus.info
                : ElsaStatus.warning,
          ),
        ],
      ),
    );
  }
}
