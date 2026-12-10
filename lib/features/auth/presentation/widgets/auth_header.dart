import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Cabecera de acceso (Penpot · B1): logo 42, «ELSA360» `title.section` y
/// «Comunidad Endurance» `body.sm` en `text.secondary`, separación 8.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    return Column(
      children: [
        const ElsaLogo(height: ElsaSize.logoAuth),
        const SizedBox(height: ElsaSpace.space2),
        Text(s.brandName, style: t.titleSection),
        const SizedBox(height: ElsaSpace.space2),
        Text(
          s.brandTagline,
          style: t.bodySm.copyWith(color: context.elsaColors.textSecondary),
        ),
      ],
    );
  }
}

/// Título de la vista (Penpot · B2): `title.section` + `body.sm` secundario,
/// separación 4.
class AuthTitle extends StatelessWidget {
  const AuthTitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.elsaText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: t.titleSection)),
        const SizedBox(height: ElsaSpace.space1),
        Text(
          subtitle,
          style: t.bodySm.copyWith(color: context.elsaColors.textSecondary),
        ),
      ],
    );
  }
}
