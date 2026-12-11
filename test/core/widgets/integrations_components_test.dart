import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget body, {bool light = false}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: light
              ? ElsaTheme.light(useGoogleFonts: false)
              : ElsaTheme.dark(useGoogleFonts: false),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: body,
            ),
          ),
        ),
      );

  testWidgets('ítem de dispositivo: estado, detalle, acciones e '
      'interruptor', (tester) async {
    final pressed = <String>[];
    bool? toggled;
    for (final light in [false, true]) {
      await pump(
        tester,
        ElsaDeviceItem(
          name: 'Strava',
          connected: true,
          onToggle: (v) => toggled = v,
          statusLabel: 'Conectado',
          status: ElsaStatus.success,
          detail: 'Última sincronización: hoy, 6:12 a. m.',
          actions: [
            ElsaDeviceAction(
              label: 'Sincronizar ahora',
              onPressed: () => pressed.add('sync'),
            ),
            const ElsaDeviceAction(label: 'Desconectar'),
          ],
        ),
        light: light,
      );
      expect(find.text('Conectado'), findsOneWidget);
      expect(
        find.text('Última sincronización: hoy, 6:12 a. m.'),
        findsOneWidget,
      );
    }
    await tester.tap(find.text('Sincronizar ahora'));
    // Sin acción: deshabilitado.
    await tester.tap(find.text('Desconectar'));
    await tester.tap(find.byType(ElsaToggle));
    await tester.pump();
    expect(pressed, ['sync']);
    expect(toggled, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('estado de pantalla con segunda acción e info card sin '
      'texto', (tester) async {
    var back = 0;
    await pump(
      tester,
      Column(
        children: [
          ElsaScreenState(
            kind: ElsaScreenStateKind.error,
            title: 'ERROR DE CONEXION',
            message: 'Mensaje',
            actionLabel: 'Reintentar',
            onAction: () {},
            secondaryLabel: 'VOLVER AL PERFIL',
            onSecondary: () => back++,
          ),
          const ElsaInfoCard(title: 'Sincroniza tus salidas automáticamente.'),
        ],
      ),
    );
    await tester.tap(find.text('VOLVER AL PERFIL'));
    expect(back, 1);
    expect(
      find.text('Sincroniza tus salidas automáticamente.'),
      findsOneWidget,
    );
  });
}
