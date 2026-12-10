import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Carga a pantalla completa (Entrada · Cargando): logo, anillo y texto
/// `title.section`, separación 24.
class AuthLoadingView extends StatelessWidget {
  const AuthLoadingView({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.elsaColors.bgCanvas,
    body: Center(
      child: Semantics(
        liveRegion: true,
        label: label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ElsaLoadingElsa(),
            if (label != null) ...[
              const SizedBox(height: ElsaSpace.space6),
              Text(label!, style: context.elsaText.titleSection),
            ],
          ],
        ),
      ),
    ),
  );
}
