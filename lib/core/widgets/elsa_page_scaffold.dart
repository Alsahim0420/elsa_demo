import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_navigation.dart';

/// Armazón de pantalla con `TitleBar (SD 11.8)` (volver y botón de tema),
/// contenido desplazable centrado (ancho de formulario) y acciones fijas
/// abajo (`CTA fijo inferior (SD 8.2)`). En escritorio se ve igual,
/// centrado.
class ElsaPageScaffold extends StatelessWidget {
  const ElsaPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.onToggleTheme,
    this.trailing,
    this.scrollable = true,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final VoidCallback? onToggleTheme;

  /// Otro control en lugar del botón de tema (p. ej. ⋯).
  final Widget? trailing;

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
        trailing:
            trailing ??
            (onToggleTheme == null
                ? null
                : ElsaThemeToggle(onPressed: onToggleTheme!)),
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
