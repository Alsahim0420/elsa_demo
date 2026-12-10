import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Sobrelínea de Entreno (`label.caps`, `text.secondary`).
class TrainingOverline extends StatelessWidget {
  const TrainingOverline(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text.toUpperCase(),
      style: context.elsaText.labelCaps.copyWith(
        color: context.elsaColors.textSecondary,
      ),
    ),
  );
}

/// Texto secundario (`body.sm`, `text.secondary`).
class TrainingCaption extends StatelessWidget {
  const TrainingCaption(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.elsaText.bodySm.copyWith(
      color: context.elsaColors.textSecondary,
    ),
  );
}

/// Tarjeta de Entreno: [ElsaCard] con padding 16, título `title.md` (con
/// algo a la derecha si hace falta) y el contenido separado 12.
class TrainingCard extends StatelessWidget {
  const TrainingCard({
    super.key,
    this.title,
    this.titleWidget,
    this.trailing,
    required this.children,
  });

  final String? title;

  /// En vez de [title] (p. ej. un título que se toca).
  final Widget? titleWidget;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final head =
        titleWidget ??
        (title == null
            ? null
            : Semantics(
                header: true,
                child: Text(title!, style: context.elsaText.titleMd),
              ));
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (head != null)
            Row(
              children: [
                Expanded(child: head),
                if (trailing != null) ...[
                  const SizedBox(width: ElsaSpace.space2),
                  trailing!,
                ],
              ],
            ),
          for (final c in children) ...[
            if (head != null || c != children.first)
              const SizedBox(height: ElsaSpace.space3),
            c,
          ],
        ],
      ),
    );
  }
}

/// Esqueletos de una vista de Entreno mientras carga.
class TrainingSkeleton extends StatelessWidget {
  const TrainingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ElsaSkeleton(height: 200, borderRadius: ElsaRadius.mdAll),
      SizedBox(height: ElsaSpace.space4),
      ElsaSkeleton(height: 120, borderRadius: ElsaRadius.mdAll),
      SizedBox(height: ElsaSpace.space4),
      ElsaSkeleton(height: 240, borderRadius: ElsaRadius.mdAll),
    ],
  );
}
