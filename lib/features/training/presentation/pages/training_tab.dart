import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../goals/presentation/pages/goal_gate_sheet.dart';
import '../../../goals/presentation/widgets/premium_sheet.dart';
import '../../../home/presentation/bloc/home/home_bloc.dart';
import '../bloc/training_today/training_today_bloc.dart';
import '../bloc/training_week/training_week_bloc.dart';
import '../widgets/training_card.dart';
import '../widgets/training_today_view.dart';
import '../widgets/training_week_view.dart';

/// Pestaña Entreno (Penpot · 05, solo móvil): «Análisis · ENTRENO», chips
/// de sección y la vista elegida. Hoy y Semana están hechas; Histórico,
/// Nutrición y Bienestar dicen «Muy pronto» (propuesto).
class TrainingTab extends StatelessWidget {
  const TrainingTab({
    super.key,
    required this.section,
    required this.onSectionChanged,
    required this.onOpenTab,
  });

  final TrainingSection section;
  final ValueChanged<TrainingSection> onSectionChanged;
  final ValueChanged<HomeTab> onOpenTab;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<TrainingTodayBloc>()..add(const TrainingTodayStarted()),
      ),
      BlocProvider(
        create: (_) => sl<TrainingWeekBloc>()..add(const TrainingWeekStarted()),
      ),
    ],
    child: _TrainingContent(
      section: section,
      onSectionChanged: onSectionChanged,
      onOpenTab: onOpenTab,
    ),
  );
}

class _TrainingContent extends StatelessWidget {
  const _TrainingContent({
    required this.section,
    required this.onSectionChanged,
    required this.onOpenTab,
  });

  final TrainingSection section;
  final ValueChanged<TrainingSection> onSectionChanged;
  final ValueChanged<HomeTab> onOpenTab;

  void _reload(BuildContext context) {
    context.read<TrainingTodayBloc>().add(const TrainingTodayRetried());
    context.read<TrainingWeekBloc>().add(const TrainingWeekRetried());
  }

  /// «Generar mi plan»: elegir un objetivo; al volver se recarga.
  Future<void> _generatePlan(BuildContext context) async {
    await showGoalGate(context);
    if (context.mounted) _reload(context);
  }

  /// «Quiero mi plan de entrenamiento»: Premium (simulado: se activa al
  /// instante) y luego elegir el objetivo del plan.
  Future<void> _wantPlan(BuildContext context) async {
    final home = context.read<HomeBloc>();
    if (!await showPremiumSheet(context)) return;
    home.add(const HomePremiumRequested());
    if (context.mounted) await _generatePlan(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final actions = TrainingActions(
      openSession: (id) =>
          Navigator.of(context)
              .pushNamed(AppRoutes.session, arguments: SessionArgs(id)),
      openCoach: () => onOpenTab(HomeTab.coach),
      connectDevice: () =>
          Navigator.of(context).pushNamed(AppRoutes.integrations),
      wantPlan: () => _wantPlan(context),
      generatePlan: () => _generatePlan(context),
      shareLocation: () =>
          Navigator.of(context).pushNamed(AppRoutes.shareLocation),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: ElsaSpace.space6),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            ElsaSpace.space4,
            ElsaSpace.space2,
            ElsaSpace.space4,
            ElsaSpace.space3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrainingOverline(s.trainingOverline),
              const SizedBox(height: ElsaSpace.space1),
              Semantics(
                header: true,
                child: Text(s.trainingTitle, style: t.titleScreen),
              ),
            ],
          ),
        ),
        ElsaChipTabs<TrainingSection>(
          semanticLabel: s.trainingSections,
          selected: section,
          onChanged: onSectionChanged,
          options: {
            TrainingSection.today: s.trainingTabToday,
            TrainingSection.week: s.trainingTabWeek,
            TrainingSection.history: s.trainingTabHistory,
            TrainingSection.nutrition: s.trainingTabNutrition,
            TrainingSection.wellness: s.trainingTabWellness,
          },
        ),
        const SizedBox(height: ElsaSpace.space4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
          child: switch (section) {
            TrainingSection.today => TrainingTodayView(actions: actions),
            TrainingSection.week => TrainingWeekView(
              onGeneratePlan: actions.generatePlan,
            ),
            _ => ElsaScreenState(
              kind: ElsaScreenStateKind.empty,
              title: s.homeSoonTitle,
              message: s.comingSoon,
            ),
          },
        ),
      ],
    );
  }
}
