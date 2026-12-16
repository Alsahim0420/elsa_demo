import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/presentation/pages/checkout_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';

const _s = AppStringsEs();

/// Pasos de la compra en la app completa (sin `pumpAndSettle`).
Future<void> billingWait(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await settle(tester);
}

Future<void> billingTap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await billingWait(tester);
}

Future<void> billingTapText(WidgetTester tester, String text) =>
    billingTap(tester, find.text(text).last);

/// Escribe en el campo con etiqueta [label].
Future<void> billingType(WidgetTester tester, String label, String text) async {
  final f = find.byWidgetPredicate(
    (w) => w is ElsaTextField && w.label == label,
  );
  await tester.ensureVisible(f);
  await tester.enterText(
    find.descendant(of: f, matching: find.byType(TextField)),
    text,
  );
  await billingWait(tester);
}

/// Marca la casilla [index] visible de la pantalla de compra.
Future<void> billingCheck(WidgetTester tester, [int index = 0]) => billingTap(
  tester,
  find
      .descendant(
        of: find.byType(CheckoutPage),
        matching: find.byType(ElsaCheckbox),
      )
      .at(index),
);

/// Desde la pantalla de compra (Freemium, pasarela en pesos): suscripción
/// mensual con tarjeta. Queda en el resultado, sin salir.
Future<void> payWithCard(
  WidgetTester tester, {
  String card = FakeBilling.cardApproved,
}) async {
  expect(find.byType(CheckoutPage), findsOneWidget);
  // «¿Cómo quieres pagar?»: suscripción (ya elegida).
  await billingTapText(tester, _s.continueLabel);
  // Plan mensual (elegido): continuar con el precio.
  await billingTap(
    tester,
    find
        .descendant(
          of: find.byType(CheckoutPage),
          matching: find.byType(ElsaButton),
        )
        .last,
  );
  // Medio: tarjeta (la pestaña abre en Nequi).
  await billingTapText(tester, _s.proMethodCard);
  await billingType(tester, _s.proCardNumber, card);
  await billingType(tester, _s.proCardHolder, 'Laura Gómez');
  await billingType(tester, _s.proCardExpiry, '12/30');
  await billingType(tester, _s.proCardCvc, '123');
  await billingCheck(tester);
  await billingTapText(tester, _s.proRegisterCard);
  // Revisión: autorizar el cobro recurrente y pagar.
  await billingCheck(tester);
  await billingTap(
    tester,
    find
        .descendant(
          of: find.byType(CheckoutPage),
          matching: find.byType(ElsaButton),
        )
        .last,
  );
  await billingWait(tester);
}

/// Compra Pro con la tarjeta aprobada y vuelve a la función («Continuar»).
Future<void> buyProAndContinue(WidgetTester tester) async {
  await payWithCard(tester);
  expect(find.text(_s.proResultActiveTitle), findsOneWidget);
  await billingTapText(tester, _s.continueLabel);
}
