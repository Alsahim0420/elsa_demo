import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/coach_team/coach_team_bloc.dart';
import '../widgets/coach_texts.dart';

/// «Tu equipo» (COA-003): los tres agentes y «Conversaciones», que en
/// Penpot es un esqueleto (las conversaciones con personas no están
/// diseñadas).
class CoachTeamView extends StatelessWidget {
  const CoachTeamView({super.key, required this.onOpenAgent});

  final ValueChanged<String> onOpenAgent;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<CoachTeamBloc>()..add(const CoachTeamStarted()),
    child: _TeamBody(onOpenAgent: onOpenAgent),
  );
}

class _TeamBody extends StatelessWidget {
  const _TeamBody({required this.onOpenAgent});

  final ValueChanged<String> onOpenAgent;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final state = context.watch<CoachTeamBloc>().state;

    return ListView(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      children: [
        Text(s.coachTeamTitle, style: t.titleSection),
        const SizedBox(height: ElsaSpace.space3),
        ...switch (state.status) {
          CoachTeamStatus.loading => const [
            ElsaSkeletonListItem(),
            SizedBox(height: ElsaSpace.space2),
            ElsaSkeletonListItem(),
          ],
          CoachTeamStatus.failure => [
            ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.coachLoadFailed,
              message: s.errorGeneric,
              actionLabel: s.retry,
              onAction: () =>
                  context.read<CoachTeamBloc>().add(const CoachTeamRetried()),
            ),
          ],
          CoachTeamStatus.ready => [
            for (final a in state.agents)
              ElsaAgentRow(
                name: a.name,
                role: s.coachRole(a.role),
                onTap: () => onOpenAgent(a.id),
              ),
          ],
        },
        const SizedBox(height: ElsaSpace.space5),
        Text(s.coachConversations, style: t.titleSection),
        const SizedBox(height: ElsaSpace.space3),
        const ElsaSkeletonListItem(),
      ],
    );
  }
}
