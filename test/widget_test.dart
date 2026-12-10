import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/app/router/app_routes.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_auth_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {bool dark = true}) => MaterialApp(
  theme: dark
      ? ElsaTheme.dark(useGoogleFonts: false)
      : ElsaTheme.light(useGoogleFonts: false),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  test('los colores semánticos coinciden con los tokens de Penpot', () {
    expect(ElsaColors.dark.bgCanvas, const Color(0xFF030700));
    expect(ElsaColors.dark.bgSurface, const Color(0xFF14180F));
    expect(ElsaColors.dark.textBrand, const Color(0xFF54CF00));
    expect(ElsaColors.light.bgCanvas, const Color(0xFFFFFFFF));
    expect(ElsaColors.light.textPrimary, const Color(0xFF1F2418));
    expect(ElsaColors.light.textBrand, const Color(0xFF266702));
    expect(ElsaColors.dark.bgOverlay, const Color(0xB3030700));
  });

  testWidgets('la galería arranca en oscuro y cambia a claro', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await initDependencies(
      authRemote: FakeAuthRemoteDataSource(latency: Duration.zero),
    );
    await tester.pumpWidget(
      const ElsaApp(
        useGoogleFonts: false,
        initialRoute: AppRoutes.designSystem,
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    BuildContext ctx() => tester.element(find.byType(ElsaAppBar));
    expect(Theme.of(ctx()).brightness, Brightness.dark);

    await tester.tap(find.byType(ElsaThemeToggle));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(Theme.of(ctx()).brightness, Brightness.light);
  });

  testWidgets('ElsaButton: tap, deshabilitado y cargando', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElsaButton(label: 'Continuar', onPressed: () => taps++),
            const ElsaButton(label: 'Off', onPressed: null),
            ElsaButton(
              label: 'Cargando',
              onPressed: () => taps++,
              loading: true,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Continuar'));
    await tester.tap(find.text('Off'), warnIfMissed: false);
    await tester.tap(find.byType(ElsaButton).last);
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(ElsaButton).first).height,
      ElsaSize.controlLg,
    );
  });

  testWidgets('ElsaSegmented cambia la opción', (tester) async {
    var selected = 'a';
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 328,
            child: ElsaSegmented<String>(
              semanticLabel: 'Periodo',
              options: const {'a': 'Semana', 'b': 'Mes'},
              selected: selected,
              onChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
        dark: false,
      ),
    );
    await tester.tap(find.text('Mes'));
    await tester.pumpAndSettle();
    expect(selected, 'b');
  });

  testWidgets('ElsaTextField de contraseña alterna la visibilidad', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const SizedBox(width: 328, child: ElsaTextField.password())),
    );
    TextField field() => tester.widget<TextField>(find.byType(TextField));
    expect(field().obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(field().obscureText, isFalse);
  });
}
