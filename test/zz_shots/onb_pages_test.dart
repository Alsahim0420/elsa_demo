import 'dart:io';

import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/auth_test_helpers.dart';
import '../features/onboarding/onboarding_test_helpers.dart';

const _fonts = '/private/tmp/claude-501/s/829635358035/scratchpad/fonts';
const s = AppStringsEs();

Future<void> _load(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

void main() {
  testWidgets('pages', (tester) async {
    final world = OnboardingWorld();
    await tester.runAsync(world.restart);
    await _load('Inter', '$_fonts/Inter.ttf');
    await _load('Inter Tight', '$_fonts/InterTight.ttf');
    await _load('Archivo', '$_fonts/Archivo.ttf');
    await _load('PhosphorRegular', 'assets/fonts/Phosphor-Regular.ttf');
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    Future<void> wait() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);
      await settle(tester);
    }
    Future<void> shot(String n) =>
        expectLater(find.byType(ElsaApp), matchesGoldenFile('$n.png'));

    await tester.pumpWidget(const ElsaApp(useGoogleFonts: false));
    await settle(tester);
    await tester.tap(find.text(s.continueWithGoogle));
    await wait();
    await tester.tap(find.text(s.intentRace));
    await settle(tester);
    await tester.tap(find.text('Gran Fondo Bogotá 2027'));
    await settle(tester);
    await shot('p1_goal');
    await tester.tap(find.text(s.continueLabel));
    await wait();
    await shot('p2_about');
    await tester.tap(find.text(s.levelIntermediate));
    await tester.tap(find.text(s.done).hitTestable());
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '68');
    await tester.enterText(find.byType(TextField).at(1), '172');
    await tester.tap(find.text(s.done).hitTestable());
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '14031990');
    await tester.tap(find.text(s.continueLabel));
    await wait();
    for (final d in ['L', 'X', 'V', 'S']) {
      await tester.tap(find.text(d).hitTestable());
    }
    await settle(tester);
    await shot('p3_availability');
    await tester.tap(find.text(s.save));
    await wait();
    await shot('p4_summary');
    await tester.tap(find.text(s.continueLabel));
    await wait();
    await shot('p5_devices');
  });
}
