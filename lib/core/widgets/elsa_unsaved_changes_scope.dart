import 'package:material_ui/material_ui.dart';

import 'elsa_dialog.dart';

/// Pide confirmación al salir de un formulario con cambios sin guardar
/// (botón volver de la `TitleBar`, gesto o botón atrás del sistema).
///
/// Propuesto: el diálogo no está en Penpot. Usa `ElsaDialog`; «Salir sin
/// guardar» descarta y sale, «Seguir editando» se queda.
///
/// Salir con `Navigator.pop` (p. ej. tras guardar) no pregunta.
class ElsaUnsavedChangesScope extends StatelessWidget {
  const ElsaUnsavedChangesScope({
    super.key,
    required this.dirty,
    required this.title,
    required this.message,
    required this.discardLabel,
    required this.keepLabel,
    required this.child,
  });

  final bool dirty;
  final String title;
  final String message;

  /// «Salir sin guardar».
  final String discardLabel;

  /// «Seguir editando».
  final String keepLabel;
  final Widget child;

  Future<void> _confirm(BuildContext context) async {
    final navigator = Navigator.of(context);
    final leave = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: title,
        message: message,
        primaryLabel: discardLabel,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: keepLabel,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    );
    if (leave ?? false) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !dirty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _confirm(context);
    },
    child: child,
  );
}
