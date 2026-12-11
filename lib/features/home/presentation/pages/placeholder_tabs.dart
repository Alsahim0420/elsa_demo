import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';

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
