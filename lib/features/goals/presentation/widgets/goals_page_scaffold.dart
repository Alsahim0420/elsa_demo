import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Armazón de las pantallas de objetivos (ver [ElsaPageScaffold]).
typedef GoalsPageScaffold = ElsaPageScaffold;

/// Cargando: tres filas esqueleto.
class GoalsLoadingView extends StatelessWidget {
  const GoalsLoadingView({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.strings.loading,
    child: const Column(
      children: [
        ElsaSkeletonListItem(),
        SizedBox(height: ElsaSpace.space4),
        ElsaSkeletonListItem(),
        SizedBox(height: ElsaSpace.space4),
        ElsaSkeletonListItem(),
      ],
    ),
  );
}

/// No se pudo cargar (propuesto: `ScreenState · error` con «Reintentar»).
class GoalsErrorView extends StatelessWidget {
  const GoalsErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ElsaScreenState(
      kind: ElsaScreenStateKind.error,
      title: s.goalsErrorTitle,
      message: message,
      actionLabel: onRetry == null ? null : s.retry,
      onAction: onRetry,
    );
  }
}

/// Encabezado de sección (`title.md`).
class GoalsSectionTitle extends StatelessWidget {
  const GoalsSectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: context.elsaText.titleMd),
  );
}

/// Sobrelínea en mayúsculas (`label.caps`, `text.secondary`).
class GoalsOverline extends StatelessWidget {
  const GoalsOverline(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: context.elsaText.labelCaps.copyWith(
      color: context.elsaColors.textSecondary,
    ),
  );
}
