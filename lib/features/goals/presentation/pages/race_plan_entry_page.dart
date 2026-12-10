import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../widgets/goals_page_scaffold.dart';
import 'goal_gate_sheet.dart';

/// `OBJ-016 · Plan de Carrera`: «Mi propia carrera» o «Carrera del
/// catálogo» (abre la puerta del objetivo).
class RacePlanEntryPage extends StatelessWidget {
  const RacePlanEntryPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    return GoalsPageScaffold(
      title: s.racePlanTitle,
      onToggleTheme: onToggleTheme,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.racePlanEntryHint,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            rows: [
              ElsaListRow(
                label: s.ownRace,
                value: '',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.ownRace),
              ),
              ElsaListRow(
                label: s.catalogRace,
                value: '',
                onTap: () => showGoalGate(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
