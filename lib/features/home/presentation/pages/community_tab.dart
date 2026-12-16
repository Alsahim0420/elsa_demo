import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../challenges/presentation/pages/challenges_tab.dart';
import '../../../clubs/presentation/pages/clubs_tab.dart';
import '../../../events/presentation/pages/events_view.dart';

/// Pestaña Comunidad: Clubes (CLUB-022), Retos (RET-007) y Eventos
/// (EVT-002). El selector es propuesto: en Penpot las pantallas tienen
/// activa la misma pestaña.
class CommunityTab extends StatelessWidget {
  const CommunityTab({
    super.key,
    required this.section,
    required this.onSectionChanged,
  });

  final CommunitySection section;
  final ValueChanged<CommunitySection> onSectionChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            ElsaSpace.space4,
            ElsaSpace.space2,
            ElsaSpace.space4,
            0,
          ),
          child: ElsaSegmented<CommunitySection>(
            options: {
              CommunitySection.clubs: s.communityClubs,
              CommunitySection.challenges: s.communityChallenges,
              CommunitySection.events: s.communityEvents,
            },
            selected: section,
            semanticLabel: s.communitySections,
            onChanged: onSectionChanged,
          ),
        ),
        Expanded(
          child: switch (section) {
            CommunitySection.clubs => const ClubsTab(),
            CommunitySection.challenges => const ChallengesTab(),
            CommunitySection.events => const EventsView(),
          },
        ),
      ],
    );
  }
}
