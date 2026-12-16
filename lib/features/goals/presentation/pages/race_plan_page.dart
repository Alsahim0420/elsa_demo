import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/race_plan.dart';
import '../bloc/race_plan/race_plan_bloc.dart';
import '../widgets/goals_page_scaffold.dart';
import '../widgets/goals_texts.dart';
import '../widgets/race_date_picker.dart';

/// `OBJ-019/014 · Plan de carrera` (Pro) y `OBJ-020 · Vista previa y
/// paywall` (Free).
class RacePlanPage extends StatelessWidget {
  const RacePlanPage({super.key, required this.args, this.onToggleTheme});

  final RacePlanArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<RacePlanBloc>()..add(RacePlanStarted(args.goalId)),
    child: _RacePlanView(onToggleTheme: onToggleTheme),
  );
}

class _RacePlanView extends StatelessWidget {
  const _RacePlanView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<RacePlanBloc>();
    return BlocConsumer<RacePlanBloc, RacePlanState>(
      listenWhen: (a, b) =>
          !a.isPro && b.isPro && b.status == RacePlanStatus.ready,
      listener: (context, _) => showElsaToast(context, message: s.proUnlocked),
      builder: (context, state) => GoalsPageScaffold(
        title: state.plan?.goalName ?? s.racePlanTitle,
        onToggleTheme: onToggleTheme,
        body: switch (state.status) {
          RacePlanStatus.loading => const GoalsLoadingView(),
          RacePlanStatus.failure => GoalsErrorView(
            message: s.goalFailure(state.failure) ?? s.goalsLoadFailed,
            onRetry: () => bloc.add(RacePlanStarted(state.goalId)),
          ),
          RacePlanStatus.ready =>
            state.isPro
                ? _PremiumPlan(state: state)
                : _PreviewPlan(state: state),
        },
      ),
    );
  }
}

/// Fecha de la carrera con su hoja para cambiarla.
class _RaceDateRow extends StatelessWidget {
  const _RaceDateRow({required this.state});

  final RacePlanState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<RacePlanBloc>();
    final plan = state.plan!;
    return ElsaListGroup(
      rows: [
        ElsaListRow(
          label: s.raceDateLabel,
          value: s.mediumDate(plan.raceDate),
          onTap: state.isBusy
              ? null
              : () async {
                  final date = await showElsaModal<DateTime>(
                    context: context,
                    builder: (_) => ChangeRaceDateSheet(
                      initial: plan.raceDate,
                      today: state.today,
                    ),
                  );
                  if (date != null) bloc.add(RacePlanDateSubmitted(date));
                },
        ),
      ],
    );
  }
}

class _PremiumPlan extends StatelessWidget {
  const _PremiumPlan({required this.state});

  final RacePlanState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<RacePlanBloc>();
    final plan = state.plan!;
    final failure = s.goalFailure(state.failure);
    final showTactics = state.tab != RacePlanTab.perKm;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GoalsOverline(s.myPlanNormal),
        const SizedBox(height: ElsaSpace.space4),
        if (state.raceIsTomorrow) ...[
          ElsaHighlightNotice(
            title: s.raceTomorrowTitle,
            message: s.raceTomorrowMessage,
          ),
          const SizedBox(height: ElsaSpace.space4),
        ],
        ElsaMetricGroup(
          metrics: [
            ElsaMetric(
              label: s.targetTime,
              value: s.durationHm(plan.targetTime),
              tone: ElsaMetricTone.brand,
            ),
            ElsaMetric(
              label: s.paceOrSpeedLabel(plan.sport),
              value: s.paceOrSpeed(plan.sport, plan.paceSeconds),
            ),
          ],
        ),
        const SizedBox(height: ElsaSpace.space4),
        _RaceDateRow(state: state),
        const SizedBox(height: ElsaSpace.space4),
        ElsaSegmented<RacePlanTab>(
          semanticLabel: s.planTabsLabel,
          options: {
            RacePlanTab.tactics: s.tabTactics,
            RacePlanTab.perKm: s.tabPerKm,
            RacePlanTab.all: s.tabAll,
          },
          selected: state.tab,
          onChanged: (tab) => bloc.add(RacePlanTabChanged(tab)),
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (showTactics) _Segments(plan: plan) else _KmSplits(plan: plan),
        if (showTactics) ...[
          const SizedBox(height: ElsaSpace.space6),
          ElsaListGroup(
            title: s.milestonesTitle,
            rows: [
              for (final m in plan.milestones)
                ElsaListRow(label: s.kmSingle(m.km), value: s.milestoneText(m)),
            ],
          ),
        ],
        if (state.tab == RacePlanTab.all) ...[
          const SizedBox(height: ElsaSpace.space6),
          ElsaListGroup(
            title: s.hydrationTitle,
            rows: [
              for (final h in plan.hydration)
                ElsaListRow(
                  label: s.hourLabel(h.hour),
                  value: s.hydrationValue(h.ml, electrolytes: h.electrolytes),
                ),
            ],
          ),
          const SizedBox(height: ElsaSpace.space6),
          ElsaListGroup(
            title: s.nutritionTitle,
            rows: [
              for (final n in plan.nutrition)
                ElsaListRow(
                  label: s.hourLabel(n.hour),
                  value: s.nutritionValue(n.gels, n.gramsPerGel),
                ),
            ],
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaNotice(kind: ElsaNoticeKind.danger, message: failure),
        ],
        const SizedBox(height: ElsaSpace.space6),
        ElsaButton(
          label: s.regeneratePlan(
            plan.regenerationsLeft,
            RacePlan.maxRegenerations,
          ),
          variant: ElsaButtonVariant.outlineBrand,
          expand: true,
          loading: state.action == RacePlanAction.regenerating,
          onPressed: state.isBusy || !plan.canRegenerate
              ? null
              : () => bloc.add(const RacePlanRegeneratePressed()),
        ),
      ],
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({required this.plan, this.onTap});

  final RacePlan plan;

  /// Free: cada fila lleva al paywall.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ElsaListGroup(
      rows: [
        for (final seg in plan.segments)
          ElsaListRow(
            label: s.kmRange(seg.fromKm, seg.toKm),
            value: s.paceOrSpeed(plan.sport, seg.paceSeconds),
            onTap: onTap,
          ),
      ],
    );
  }
}

class _KmSplits extends StatelessWidget {
  const _KmSplits({required this.plan});

  final RacePlan plan;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final paces = plan.kmPaces;
    return ElsaListGroup(
      rows: [
        for (var i = 0; i < paces.length; i++)
          ElsaListRow(
            label: s.kmSingle(i + 1),
            value: s.paceOrSpeed(plan.sport, paces[i]),
          ),
      ],
    );
  }
}

/// `OBJ-020`: métricas con información, tramos y el paywall.
class _PreviewPlan extends StatelessWidget {
  const _PreviewPlan({required this.state});

  final RacePlanState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final plan = state.plan!;
    final failure = s.goalFailure(state.failure);
    void info(String message) =>
        showElsaToast(context, message: message, status: ElsaStatus.info);
    void premium() => requestPro(context, ProFeature.racePlans);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GoalsOverline(s.myPlanPreview),
        const SizedBox(height: ElsaSpace.space4),
        ElsaMetricGroup(
          metrics: [
            ElsaMetric(
              label: s.targetTime,
              value: s.durationHm(plan.targetTime),
              tone: ElsaMetricTone.brand,
              onInfo: () => info(s.targetTimeInfo),
            ),
            ElsaMetric(
              label: s.paceOrSpeedLabel(plan.sport),
              value: s.paceOrSpeed(plan.sport, plan.paceSeconds),
              tone: ElsaMetricTone.warning,
              onInfo: () => info(s.paceInfo),
            ),
            ElsaMetric(
              label: s.goalDistanceLabel,
              value: s.km(plan.distanceKm),
              tone: ElsaMetricTone.danger,
              onInfo: () => info(s.distanceInfo),
            ),
          ],
        ),
        const SizedBox(height: ElsaSpace.space4),
        _RaceDateRow(state: state),
        const SizedBox(height: ElsaSpace.space4),
        _Segments(plan: plan, onTap: state.isBusy ? null : premium),
        const SizedBox(height: ElsaSpace.space4),
        ElsaNotice(kind: ElsaNoticeKind.warning, message: s.freeNoFueling),
        const SizedBox(height: ElsaSpace.space4),
        ElsaCtaCard(
          title: s.goPremiumTitle,
          body: s.goPremiumBody,
          actionLabel: s.becomePremium,
          onAction: state.isBusy ? () {} : premium,
        ),
        if (failure != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaNotice(kind: ElsaNoticeKind.danger, message: failure),
        ],
      ],
    );
  }
}

/// «Cambiar la fecha de la carrera». Devuelve la fecha con «Guardar fecha».
class ChangeRaceDateSheet extends StatefulWidget {
  const ChangeRaceDateSheet({
    super.key,
    required this.initial,
    required this.today,
  });

  final DateTime initial;
  final DateTime today;

  @override
  State<ChangeRaceDateSheet> createState() => _ChangeRaceDateSheetState();
}

class _ChangeRaceDateSheetState extends State<ChangeRaceDateSheet> {
  late DateTime _date = widget.initial;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    return ElsaModal(
      title: s.changeDateTitle,
      message: s.changeDateMessage,
      closeLabel: s.close,
      onClose: nav.pop,
      body: RaceDatePicker(
        value: _date,
        today: widget.today,
        onChanged: (d) => setState(() => _date = d),
      ),
      actions: [
        ElsaButton(
          label: s.saveDate,
          expand: true,
          onPressed: () => nav.pop(_date),
        ),
        ElsaButton(
          label: s.cancel,
          variant: ElsaButtonVariant.outlineNeutral,
          expand: true,
          onPressed: nav.pop,
        ),
      ],
    );
  }
}
