import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<List<double>> pumpPicker(WidgetTester tester, {double? value}) async {
    final changes = <double>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: ElsaTheme.dark(useGoogleFonts: false),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ElsaRulerPicker(
              label: 'Peso',
              unit: 'kg',
              value: value,
              min: 30,
              max: 250,
              initialValue: 70,
              step: 0.5,
              decimals: 1,
              hint: 'Desliza',
              decreaseLabel: 'Restar',
              increaseLabel: 'Sumar',
              onChanged: (v) => setState(() {
                value = v;
                changes.add(v);
              }),
            ),
          ),
        ),
      ),
    );
    return changes;
  }

  testWidgets('sin valor muestra el inicial atenuado y la pista', (
    tester,
  ) async {
    await pumpPicker(tester);
    expect(find.text('70,0 kg', findRichText: true), findsOneWidget);
    expect(find.text('Desliza'), findsOneWidget);
  });

  testWidgets('− y + avanzan un paso y ocultan la pista', (tester) async {
    final changes = await pumpPicker(tester);
    await tester.tap(find.byIcon(ElsaIcons.plus));
    await tester.pumpAndSettle();
    expect(changes, [70.5]);
    expect(find.text('Desliza'), findsNothing);
    await tester.tap(find.byIcon(ElsaIcons.minus));
    await tester.tap(find.byIcon(ElsaIcons.minus));
    await tester.pumpAndSettle();
    expect(changes.last, 69.5);
  });

  testWidgets('arrastrar la regla cambia el valor y se ajusta a una marca', (
    tester,
  ) async {
    final changes = await pumpPicker(tester, value: 70);
    // Hacia la izquierda: valores mayores (10 px por marca de 0,5 kg).
    await tester.timedDrag(
      find.byType(SingleChildScrollView),
      const Offset(-100, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(changes, isNotEmpty);
    final last = changes.last;
    expect(last, greaterThan(70));
    expect((last * 2) % 1, 0); // múltiplo de 0,5
    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scroll.controller!.offset % ElsaSpace.space2_5, closeTo(0, 0.01));
  });
}
