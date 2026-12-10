import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../goals/presentation/widgets/training_entry_card.dart';
import '../../../onboarding/presentation/bloc/getting_started/getting_started_bloc.dart';
import '../../../onboarding/presentation/widgets/getting_started_section.dart';

/// Entreno (marcador de posición hasta «05 · Entrenamiento»): la entrada
/// provisional a objetivos, plan de carrera y sesiones.
class TrainingPlaceholderTab extends StatelessWidget {
  const TrainingPlaceholderTab({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(ElsaSpace.space4),
    children: const [TrainingEntryCard()],
  );
}

/// Coach o Comunidad: aún no implementadas («Muy pronto», propuesto).
class ComingSoonTab extends StatelessWidget {
  const ComingSoonTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Center(
      child: SingleChildScrollView(
        child: ElsaScreenState(
          kind: ElsaScreenStateKind.empty,
          title: s.homeSoonTitle,
          message: s.comingSoon,
        ),
      ),
    );
  }
}

/// Mi Perfil (marcador de posición hasta «07 · Perfil»): esqueletos con la
/// entrada «Primeros pasos» si la tarjeta se cerró (ONB-016).
class ProfilePlaceholderTab extends StatelessWidget {
  const ProfilePlaceholderTab({super.key, required this.onReopened});

  final VoidCallback onReopened;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GettingStartedBloc>().state;
    final showEntry = state.ready && state.hidden && !state.allDone;
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space2,
      ),
      children: [
        const ElsaSkeleton(height: 160, borderRadius: ElsaRadius.mdAll),
        const SizedBox(height: ElsaSpace.space4),
        const ElsaSkeleton(height: 64, borderRadius: ElsaRadius.mdAll),
        const SizedBox(height: ElsaSpace.space4),
        if (showEntry) ...[
          GettingStartedProfileEntry(onReopened: onReopened),
          const SizedBox(height: ElsaSpace.space4),
        ],
        const ElsaSkeleton(height: 200, borderRadius: ElsaRadius.mdAll),
      ],
    );
  }
}
