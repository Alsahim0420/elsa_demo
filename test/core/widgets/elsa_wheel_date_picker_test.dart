import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _months = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', //
  'Jul', 'Ago', 'Sept', 'Oct', 'Nov', 'Dic',
];

void main() {
  Future<List<DateTime>> pumpPicker(
    WidgetTester tester, {
    DateTime? value,
    DateTime? lastDate,
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final changes = <DateTime>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: ElsaTheme.dark(useGoogleFonts: false),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ElsaWheelDatePicker(
              value: value,
              firstDate: DateTime(1926),
              lastDate: lastDate ?? DateTime(2010, 12, 31),
              initialDate: DateTime(1996),
              monthLabels: _months,
              describe: (d) => '${d.day}-${d.month}-${d.year}',
              caption: (d) => '${2026 - d.year} años',
              hint: 'Gira',
              dayLabel: 'Día',
              monthLabel: 'Mes',
              yearLabel: 'Año',
              onChanged: (d) => setState(() {
                value = d;
                changes.add(d);
              }),
            ),
          ),
        ),
      ),
    );
    return changes;
  }

  testWidgets('sin valor muestra la fecha inicial, la edad y la pista', (
    tester,
  ) async {
    await pumpPicker(tester);
    expect(find.text('1-1-1996'), findsOneWidget);
    expect(find.text('30 años'), findsOneWidget);
    expect(find.text('Gira'), findsOneWidget);
  });

  testWidgets('tocar una opción la elige', (tester) async {
    final changes = await pumpPicker(tester);
    await tester.tap(find.text('1995'));
    await tester.pumpAndSettle();
    expect(changes.last, DateTime(1995));
    expect(find.text('Gira'), findsNothing);

    await tester.tap(find.text('Mar'));
    await tester.pumpAndSettle();
    expect(changes.last, DateTime(1995, 3));
  });

  testWidgets('el día se ajusta al mes (31 de enero → febrero)', (
    tester,
  ) async {
    final changes = await pumpPicker(tester, value: DateTime(2001, 1, 31));
    await tester.tap(find.text('Feb'));
    await tester.pumpAndSettle();
    expect(changes.last, DateTime(2001, 2, 28));
    expect(find.text('28-2-2001'), findsOneWidget);
  });

  testWidgets('no pasa de la fecha máxima', (tester) async {
    final changes = await pumpPicker(
      tester,
      value: DateTime(2010, 4, 20),
      lastDate: DateTime(2010, 5, 15),
    );
    await tester.tap(find.text('Jun'));
    await tester.pumpAndSettle();
    expect(changes.last, DateTime(2010, 5, 15));
  });
}
