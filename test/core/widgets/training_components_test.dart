import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget body, {
    bool light = false,
    bool reduceMotion = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: light
          ? ElsaTheme.light(useGoogleFonts: false)
          : ElsaTheme.dark(useGoogleFonts: false),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 720),
          disableAnimations: reduceMotion,
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: body,
          ),
        ),
      ),
    ),
  );

  testWidgets('chips de sección: cambian la selección', (tester) async {
    var selected = 0;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, set) => ElsaChipTabs<int>(
          semanticLabel: 'Secciones',
          selected: selected,
          onChanged: (i) => set(() => selected = i),
          options: const {0: 'Hoy', 1: 'Semana', 2: 'Histórico'},
        ),
      ),
    );
    await tester.tap(find.text('Semana'));
    await tester.pump();
    expect(selected, 1);
  });

  testWidgets('carrusel: desliza, toca los dots y respeta los límites', (
    tester,
  ) async {
    var index = 0;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, set) => ElsaCarousel(
          semanticLabel: 'Estado',
          index: index,
          onChanged: (i) => set(() => index = i),
          pages: const [
            SizedBox(height: 100, child: Text('Uno')),
            SizedBox(height: 200, child: Text('Dos')),
            SizedBox(height: 50, child: Text('Tres')),
          ],
        ),
      ),
    );
    await tester.fling(find.text('Uno'), const Offset(-300, 0), 1000);
    await tester.pump(const Duration(milliseconds: 400));
    expect(index, 1);
    expect(find.text('Dos'), findsOneWidget);

    final dots = find.descendant(
      of: find.byType(ElsaPageIndicator),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(dots.last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(index, 2);

    await tester.fling(find.text('Tres'), const Offset(-300, 0), 1000);
    await tester.pump(const Duration(milliseconds: 400));
    expect(index, 2);
  });

  testWidgets('selector de semana: la flecha sin acción queda deshabilitada', (
    tester,
  ) async {
    var next = 0;
    await pump(
      tester,
      ElsaWeekSwitcher(
        label: '7 dic a 13 dic',
        previousLabel: 'Semana anterior',
        nextLabel: 'Semana siguiente',
        onPrevious: null,
        onNext: () => next++,
      ),
    );
    await tester.tap(find.bySemanticsLabel('Semana anterior'));
    await tester.tap(find.bySemanticsLabel('Semana siguiente'));
    expect(next, 1);
    expect(find.text('7 dic a 13 dic'), findsOneWidget);
  });

  testWidgets('calendario de carga: abre la semana y sus días', (tester) async {
    int? open;
    var opened = '';
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, set) => ElsaLoadCalendar(
          expandedIndex: open,
          onToggle: (i) => set(() => open = open == i ? null : i),
          weeks: [
            ElsaLoadWeek(
              label: '30 nov a 6 dic',
              value: '5h 20m · 340 TSS',
              days: [
                ElsaLoadDay(
                  label: 'Lun 30',
                  value: 'Rodaje Z2 · 1h 30m',
                  onTap: () => opened = 'lun',
                ),
                const ElsaLoadDay(label: 'Mar 1', value: 'Sin sesiones'),
              ],
            ),
            const ElsaLoadWeek(
              label: '7 dic a 13 dic · abierta',
              value: '45m / 3h 55m',
              current: true,
            ),
          ],
        ),
      ),
    );
    expect(find.text('Rodaje Z2 · 1h 30m'), findsNothing);
    await tester.tap(find.text('30 nov a 6 dic'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Rodaje Z2 · 1h 30m'));
    expect(opened, 'lun');
    expect(find.text('Sin sesiones'), findsOneWidget);
  });

  testWidgets('escala, columnas y líneas en ambos temas, con resumen '
      'accesible y sin animación si se reduce movimiento', (tester) async {
    for (final light in [false, true]) {
      await pump(
        tester,
        light: light,
        reduceMotion: light,
        Column(
          children: [
            const ElsaReadinessScale(
              labels: [
                'Recuperando',
                'Óptimo',
                'Productivo',
                'Entrenando fuerte',
              ],
              index: 1,
            ),
            const ElsaTrackColumns(
              semanticLabel: 'Realizado 45m de 3h 55m planificado.',
              doneLabel: 'Realizado',
              plannedLabel: 'Planificado',
              missedLabel: 'No realizado',
              days: [
                ElsaTrackDay(label: 'L', done: 45),
                ElsaTrackDay(label: 'M', missed: 90),
                ElsaTrackDay(label: 'X', planned: 60, highlighted: true),
                ElsaTrackDay(label: 'J'),
                ElsaTrackDay(label: 'V'),
                ElsaTrackDay(label: 'S'),
                ElsaTrackDay(label: 'D'),
              ],
            ),
            ElsaLineChart(
              semanticLabel: 'Balance: gráfica de 3 días.',
              zeroLine: true,
              firstLabel: '8 dic',
              lastLabel: '10 dic',
              series: const [
                ElsaLineSeries(
                  label: 'Forma',
                  values: [3, -2, -1],
                  color: Color(0xFF54CF00),
                ),
                ElsaLineSeries(
                  label: 'ACWR',
                  values: [0.6, 0.7, 0.59],
                  color: Color(0xFFFFD700),
                  secondary: true,
                ),
              ],
            ),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('Estado: Óptimo, 2 de 4'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Realizado 45m de 3h 55m planificado.'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Balance: gráfica de 3 días.'),
        findsOneWidget,
      );
      expect(find.text('No realizado'), findsOneWidget);
    }
  });

  testWidgets('aviso de la gráfica: aparece bajo el ancla y se cierra al '
      'tocar fuera', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (anchor) => ElsaButton(
          label: 'Zonas',
          onPressed: () => showElsaChartNotice(
            context: anchor,
            anchor: anchor,
            title: 'Zonas Coggan 7',
            message: 'Sin datos suficientes para este periodo',
          ),
        ),
      ),
    );
    await tester.tap(find.text('Zonas'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Zonas Coggan 7'), findsOneWidget);
    await tester.tapAt(const Offset(700, 500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Zonas Coggan 7'), findsNothing);
  });
}
