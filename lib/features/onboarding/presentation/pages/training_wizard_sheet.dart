import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/training.dart';
import '../bloc/training_wizard/training_wizard_bloc.dart';
import '../widgets/onboarding_texts.dart';
import '../widgets/wizard_about_you_step.dart';
import '../widgets/wizard_availability_step.dart';
import '../widgets/wizard_goal_step.dart';
import '../widgets/wizard_summary_step.dart';

/// Abre el asistente «Preparar el entreno» (ONB-011 a ONB-014). Retoma el
/// borrador si la persona lo cerró antes.
Future<void> showTrainingWizard(BuildContext context) => showElsaModal<void>(
  context: context,
  builder: (_) => BlocProvider(
    create: (_) => sl<TrainingWizardBloc>()..add(const TrainingWizardStarted()),
    child: const TrainingWizardSheet(),
  ),
);

class TrainingWizardSheet extends StatelessWidget {
  const TrainingWizardSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<TrainingWizardBloc>();

    void close() {
      bloc.add(const TrainingWizardClosed());
      Navigator.of(context).pop();
    }

    return BlocConsumer<TrainingWizardBloc, TrainingWizardState>(
      listenWhen: (a, b) =>
          a.status != b.status && b.status == TrainingWizardStatus.finished,
      listener: (context, _) => Navigator.of(context).pop(),
      builder: (context, state) {
        final step = state.step;
        final primaryLabel = switch (step) {
          WizardStep.goal || WizardStep.aboutYou => s.continueLabel,
          WizardStep.availability => s.save,
          WizardStep.summary => s.startTraining,
        };
        // Tocar fuera o el «atrás» del sistema cierran como la X.
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) close();
          },
          child: ElsaModal(
            title: s.wizardTitle(step),
            closeLabel: s.close,
            backLabel: s.previousStep,
            onClose: close,
            onBack: state.previousStep == null || state.isBusy
                ? null
                : () => bloc.add(const TrainingWizardBackPressed()),
            pageCount: state.pageCount,
            pageIndex: state.pageIndex,
            body: Semantics(
              label: s.wizardStepOf(state.pageIndex + 1, state.pageCount),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  switch (step) {
                    WizardStep.goal => const WizardGoalStep(),
                    WizardStep.aboutYou => const WizardAboutYouStep(),
                    WizardStep.availability => const WizardAvailabilityStep(),
                    WizardStep.summary => const WizardSummaryStep(),
                  },
                  if (state.failure != null) ...[
                    const SizedBox(height: ElsaSpace.space6),
                    ElsaNotice(
                      kind: ElsaNoticeKind.danger,
                      message: s.onboardingFailure(state.failure!),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              ElsaButton(
                label: primaryLabel,
                expand: true,
                loading: state.isBusy,
                onPressed: state.isBusy
                    ? null
                    : () => bloc.add(const TrainingWizardNextPressed()),
              ),
            ],
          ),
        );
      },
    );
  }
}
