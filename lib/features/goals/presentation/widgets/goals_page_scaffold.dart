import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Armazón de las pantallas de objetivos: `TitleBar` con volver y botón de
/// tema, contenido desplazable centrado (ancho de formulario) y acciones
/// abajo. En escritorio se ve igual, centrado (el diseño de escritorio
/// queda pendiente).
class GoalsPageScaffold extends StatelessWidget {
  const GoalsPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.onToggleTheme,
    this.scrollable = true,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final VoidCallback? onToggleTheme;

  /// `false` si [body] ya se desplaza solo.
  final bool scrollable;

  static const contentPadding = EdgeInsets.fromLTRB(
    ElsaSpace.space4,
    ElsaSpace.space4,
    ElsaSpace.space4,
    ElsaSpace.space6,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Scaffold(
      backgroundColor: c.bgCanvas,
      appBar: ElsaTitleBar(
        title: title,
        onBack: () => Navigator.of(context).maybePop(),
        trailing: onToggleTheme == null
            ? null
            : ElsaThemeToggle(onPressed: onToggleTheme!),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ElsaSize.formMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: scrollable
                      ? SingleChildScrollView(
                          padding: contentPadding,
                          child: body,
                        )
                      : body,
                ),
                if (actions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      ElsaSpace.space4,
                      0,
                      ElsaSpace.space4,
                      ElsaSpace.space6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final a in actions) ...[
                          if (a != actions.first)
                            const SizedBox(height: ElsaSpace.space2),
                          a,
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
