import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget body, {
    bool light = false,
    PreferredSizeWidget? appBar,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: light
          ? ElsaTheme.light(useGoogleFonts: false)
          : ElsaTheme.dark(useGoogleFonts: false),
      home: Scaffold(
        appBar: appBar,
        body: Padding(padding: const EdgeInsets.all(16), child: body),
      ),
    ),
  );

  test('contador de la campana: nada, número o «9+»', () {
    expect(ElsaNotificationBell.counterLabel(0), isNull);
    expect(ElsaNotificationBell.counterLabel(3), '3');
    expect(ElsaNotificationBell.counterLabel(9), '9');
    expect(ElsaNotificationBell.counterLabel(12), '9+');
  });

  testWidgets('barra superior en 360: el chip largo se recorta sin '
      'desbordar', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var taps = 0;
    for (final light in [false, true]) {
      await pump(
        tester,
        const SizedBox.shrink(),
        light: light,
        appBar: ElsaAppTopBar(
          actions: [
            Flexible(
              child: ElsaPlanChip(
                label: 'Quiero ser Premium ahora mismo',
                onPressed: () => taps++,
              ),
            ),
            ElsaThemeToggle(onPressed: () {}),
            const ElsaNotificationBell(count: 12, semanticLabel: 'Avisos'),
            ElsaIconButton(
              icon: ElsaIcons.calendarDots,
              onPressed: () {},
              semanticLabel: 'Calendario',
            ),
            const ElsaAvatar(name: 'Laura'),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('9+'), findsOneWidget);
    }
    await tester.tap(find.byType(ElsaPlanChip));
    expect(taps, 1);
  });

  testWidgets('menú contextual: abre bajo el ancla y devuelve la opción', (
    tester,
  ) async {
    String? chosen;
    await pump(
      tester,
      Align(
        alignment: Alignment.topRight,
        child: Builder(
          builder: (anchor) => ElsaButton(
            label: 'Abrir',
            onPressed: () async {
              chosen = await showElsaContextMenu<String>(
                context: anchor,
                anchor: anchor,
                items: const [
                  ElsaContextMenuItem(value: 'perfil', label: 'Mi Perfil'),
                  ElsaContextMenuItem(value: 'salir', label: 'Cerrar sesión'),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Mi Perfil')).dy,
      greaterThan(tester.getBottomLeft(find.text('Abrir')).dy),
    );
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(chosen, 'salir');
    expect(find.text('Mi Perfil'), findsNothing);

    // Tocar fuera lo cierra sin elegir.
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 500));
    await tester.pumpAndSettle();
    expect(chosen, isNull);
  });

  testWidgets('fila con imagen y sin miniatura', (tester) async {
    var taps = 0;
    await pump(
      tester,
      Column(
        children: [
          ElsaMediaRow(
            title: 'Gran Fondo Medellín',
            body: 'Próximo evento con tu comunidad · en 12 días',
            onTap: () => taps++,
          ),
          const ElsaMediaRow(title: 'Z2 suave 45 min', thumbnail: false),
        ],
      ),
    );
    expect(find.byIcon(ElsaIcons.caretRight), findsNWidgets(2));
    await tester.tap(find.text('Gran Fondo Medellín'));
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(ElsaMediaRow).last).height,
      lessThan(tester.getSize(find.byType(ElsaMediaRow).first).height),
    );
  });

  testWidgets('deslizar para refrescar llama a onRefresh', (tester) async {
    var refreshed = 0;
    await pump(
      tester,
      ElsaRefresh(
        onRefresh: () async => refreshed++,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [SizedBox(height: 100, child: Text('contenido'))],
        ),
      ),
    );
    await tester.fling(find.text('contenido'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(refreshed, 1);
  });
}
