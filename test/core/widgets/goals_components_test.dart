import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child, {bool light = false}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: light
              ? ElsaTheme.light(useGoogleFonts: false)
              : ElsaTheme.dark(useGoogleFonts: false),
          home: Scaffold(
            body: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      );

  testWidgets('ElsaToast con acción la muestra debajo y la ejecuta', (
    tester,
  ) async {
    var undone = 0;
    await pump(
      tester,
      ElsaToast(
        message: 'Sesión marcada como hecha',
        actionLabel: 'Deshacer · 72h',
        onAction: () => undone++,
      ),
    );
    final message = tester.getTopLeft(find.text('Sesión marcada como hecha'));
    final action = tester.getTopLeft(find.text('Deshacer · 72h'));
    expect(action.dy, greaterThan(message.dy));
    await tester.tap(find.text('Deshacer · 72h'));
    expect(undone, 1);
  });

  testWidgets('showElsaToast con acción la ejecuta y se cierra', (
    tester,
  ) async {
    var undone = 0;
    await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showElsaToast(
            context,
            message: 'Hecha',
            actionLabel: 'Deshacer',
            onAction: () => undone++,
          ),
          child: const Text('abrir'),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Hecha'), findsNothing);
  });

  test('TimeMaskFormatter pone los dos puntos y corta a 4 dígitos', () {
    const f = TimeMaskFormatter();
    TextEditingValue edit(String text) => f.formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(text: text),
    );
    expect(edit('6').text, '6');
    expect(edit('063').text, '06:3');
    expect(edit('06:30').text, '06:30');
    expect(edit('063099').text, '06:30');
    expect(edit('a1b2').text, '12');
  });

  testWidgets('ElsaTimeField usa teclado numérico y la máscara', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? last;
    await pump(
      tester,
      ElsaTimeField(
        label: 'Hora de largada',
        controller: controller,
        onChanged: (v) => last = v,
      ),
    );
    await tester.enterText(find.byType(TextField), '0715');
    expect(last, '07:15');
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, TextInputType.number);
    expect(field.inputFormatters!.single, isA<TextInputFormatter>());
  });

  testWidgets('ElsaSessionProfile: alto 160 y pie, anunciado con el bloque', (
    tester,
  ) async {
    await pump(
      tester,
      const ElsaSessionProfile(
        label: 'Calentamiento',
        caption: '10 min en zona 1',
      ),
    );
    expect(tester.getSize(find.byType(ElsaSessionProfile)).height, 160);
    expect(
      find.bySemanticsLabel('Calentamiento: 10 min en zona 1'),
      findsOneWidget,
    );
  });

  for (final light in [false, true]) {
    testWidgets(
      'ElsaElevationProfile se dibuja (tema ${light ? 'claro' : 'oscuro'})',
      (tester) async {
        await pump(
          tester,
          const ElsaElevationProfile(
            points: [Offset(0, 1500), Offset(10, 1600), Offset(20, 1550)],
            semanticLabel: 'Perfil: 20 km · 100 m D+',
            startLabel: '0 km',
            endLabel: '20 km',
          ),
          light: light,
        );
        await tester.pumpAndSettle();
        expect(find.text('20 km'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Perfil: 20 km · 100 m D+'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('ElsaListRow recorta valores largos sin desbordar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      const ElsaListGroup(
        rows: [
          ElsaListRow(
            label: 'Sesión de hoy',
            value: 'Sesión de ciclismo · 60 min con un texto muy largo',
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
