import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/getting_started.dart';
import '../bloc/getting_started/getting_started_bloc.dart';
import '../pages/basic_data_sheet.dart';
import '../pages/training_wizard_sheet.dart';
import 'onboarding_texts.dart';

/// Abre la pantalla de cada paso. Los que aún no tienen diseño avisan «Muy
/// pronto».
Future<void> openGettingStartedStep(
  BuildContext context,
  GettingStartedStep step,
) async {
  switch (step) {
    case GettingStartedStep.completeProfile:
      await showBasicDataSheet(context);
    case GettingStartedStep.syncDevices:
      await Navigator.of(context).pushNamed(AppRoutes.devices);
    case GettingStartedStep.seasonGoals:
      await showTrainingWizard(context);
    case GettingStartedStep.aiTeam ||
        GettingStartedStep.connectPeople ||
        GettingStartedStep.joinCommunities ||
        GettingStartedStep.nearbyEvents ||
        GettingStartedStep.nutrition:
      showElsaToast(
        context,
        message: context.strings.comingSoon,
        status: ElsaStatus.info,
      );
  }
}

/// `ONB-015 · Tarjeta de primeros pasos en Inicio`. Se oculta si la persona
/// la cerró o si ya hizo todo. Requiere un [GettingStartedBloc] arriba.
class GettingStartedSection extends StatelessWidget {
  const GettingStartedSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<GettingStartedBloc>().state;
    final bloc = context.read<GettingStartedBloc>();
    if (!state.ready || state.hidden || state.allDone) {
      return const SizedBox.shrink();
    }
    return ElsaGettingStartedCard(
      title: s.gettingStartedTitle,
      expanded: state.expanded,
      onToggleExpanded: () => bloc.add(const GettingStartedToggled()),
      onHide: () => bloc.add(const GettingStartedHidden()),
      steps: [
        for (final step in GettingStartedStep.values)
          ElsaGettingStartedStep(
            label: s.stepLabel(step),
            done: state.completed.contains(step),
            onTap: () => openGettingStartedStep(context, step),
          ),
      ],
    );
  }
}

/// `ONB-016 · Entrada Primeros pasos del perfil`: aparece en Mi Perfil si se
/// cerró la tarjeta. Toda la card es el botón: la vuelve a mostrar en
/// Inicio y llama a [onReopened] (p. ej. para cambiar de pestaña).
class GettingStartedProfileEntry extends StatelessWidget {
  const GettingStartedProfileEntry({super.key, this.onReopened});

  final VoidCallback? onReopened;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<GettingStartedBloc>().state;
    if (!state.ready || !state.hidden || state.allDone) {
      return const SizedBox.shrink();
    }
    return ElsaInfoCard(
      title: s.gettingStartedEntryTitle(state.doneCount, state.total),
      body: s.gettingStartedEntryBody,
      onTap: () {
        context.read<GettingStartedBloc>().add(const GettingStartedReopened());
        onReopened?.call();
      },
    );
  }
}
