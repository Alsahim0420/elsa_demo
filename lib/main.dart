import 'package:material_ui/material_ui.dart';

import 'core/theme/theme.dart';
import 'features/design_system/design_system_page.dart';

void main() {
  runApp(const ElsaApp());
}

/// Oscuro por defecto: la app no sigue el tema del sistema; el claro solo
/// aparece si la persona lo elige con el botón de tema.
class ElsaApp extends StatefulWidget {
  const ElsaApp({super.key, this.useGoogleFonts = true});

  /// `false` en tests, para no descargar fuentes.
  final bool useGoogleFonts;

  @override
  State<ElsaApp> createState() => _ElsaAppState();
}

class _ElsaAppState extends State<ElsaApp> {
  ThemeMode _mode = ThemeMode.dark;

  void _toggleTheme() => setState(() {
    _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ELSA 360',
      debugShowCheckedModeBanner: false,
      theme: ElsaTheme.light(useGoogleFonts: widget.useGoogleFonts),
      darkTheme: ElsaTheme.dark(useGoogleFonts: widget.useGoogleFonts),
      themeMode: _mode,
      home: DesignSystemPage(onToggleTheme: _toggleTheme),
    );
  }
}
