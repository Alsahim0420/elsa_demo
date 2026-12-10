import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/app/router/app_routes.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/login_page.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/register_page.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/verify_account_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_helpers.dart';

const s = AppStringsEs();

Future<void> fillForm(
  WidgetTester tester, {
  String name = 'Carlos Rueda',
  String email = 'carlos@ejemplo.co',
  String password = 'elsa1234',
}) async {
  await tester.enterText(textField(0), name);
  await tester.enterText(textField(1), email);
  await tester.enterText(textField(2), password);
  await settle(tester);
}

void main() {
  setUp(initTestDependencies);

  testWidgets('muestra la pantalla «Vacío» del diseño', (tester) async {
    await pumpAuthPage(tester, const RegisterPage());

    expect(find.text(s.registerTitle), findsOneWidget);
    expect(find.text(s.registerSubtitle), findsOneWidget);
    expect(find.text(s.continueWithGoogle), findsOneWidget);
    expect(find.text(s.continueWithApple), findsOneWidget);
    expect(find.text('NOMBRE COMPLETO'), findsOneWidget);
    expect(find.text('EMAIL'), findsOneWidget);
    expect(find.text('CONTRASEÑA'), findsOneWidget);
    expect(find.text(s.acceptTermsLabel), findsOneWidget);
    expect(find.text(s.termsOfService), findsOneWidget);
    expect(find.text(s.privacyPolicy), findsOneWidget);
    expect(find.text(s.registerButton), findsOneWidget);
    expect(find.text(s.signInLink), findsOneWidget);
    expect(find.byType(ElsaHighlightNotice), findsNothing);
  });

  testWidgets('valida todos los campos al pulsar CREAR CUENTA', (tester) async {
    await pumpAuthPage(tester, const RegisterPage());
    await tester.tap(find.text(s.registerButton));
    await settle(tester);

    expect(find.text(s.validationNameEmpty), findsOneWidget);
    expect(find.text(s.validationEmailEmpty), findsOneWidget);
    expect(find.text(s.validationPasswordEmpty), findsOneWidget);
    expect(find.text(s.validationTermsRequired), findsOneWidget);

    await fillForm(tester, email: 'carlos@', password: '1234');
    expect(find.text(s.validationEmailInvalid), findsOneWidget);
    expect(find.text(s.validationPasswordTooShort(8)), findsOneWidget);
  });

  testWidgets('«Falta aceptar»: solo falla la casilla de términos', (
    tester,
  ) async {
    await pumpAuthPage(tester, const RegisterPage());
    await fillForm(tester);
    await tester.tap(find.text(s.registerButton));
    await settle(tester);

    expect(find.text(s.validationTermsRequired), findsOneWidget);
    expect(find.text(s.validationNameEmpty), findsNothing);
    expect(find.byType(VerifyAccountPage), findsNothing);

    await tester.tap(find.text(s.acceptTermsLabel));
    await settle(tester);
    expect(find.text(s.validationTermsRequired), findsNothing);
  });

  testWidgets('correo ya registrado muestra el aviso', (tester) async {
    await pumpAuthPage(tester, const RegisterPage());
    await fillForm(tester, email: 'existe@ejemplo.co');
    await tester.tap(find.text(s.acceptTermsLabel));
    await tester.tap(find.text(s.registerButton));
    await settle(tester);

    expect(find.text(s.errorEmailInUse), findsOneWidget);
  });

  testWidgets('«Con código de referido» muestra quién invitó', (tester) async {
    await pumpAuthPage(
      tester,
      const RegisterPage(args: RegisterArgs(referralCode: 'LAURA7Q')),
    );
    await settle(tester);

    expect(find.text(s.referralTitle('Laura Martínez')), findsOneWidget);
    expect(
      find.text(s.referralMessage('LAURA7Q', 'Laura Martínez')),
      findsOneWidget,
    );
  });

  testWidgets('flujo completo: Regístrate → verificar → dispositivo → Inicio', (
    tester,
  ) async {
    useTallScreen(tester);
    await tester.pumpWidget(const ElsaApp(useGoogleFonts: false));
    await settle(tester);
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.tap(find.text(s.signUpLink));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(RegisterPage), findsOneWidget);

    await fillForm(tester);
    await tester.tap(find.text(s.acceptTermsLabel));
    await tester.tap(find.text(s.registerButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);

    expect(find.byType(VerifyAccountPage), findsOneWidget);
    expect(find.text(s.verifySubtitle('carlos@ejemplo.co')), findsOneWidget);
    expect(find.text(s.verifyNotice), findsOneWidget);

    await tester.enterText(textField(0), '000000');
    await tester.tap(find.text(s.verifyButton));
    await settle(tester);
    expect(find.text(s.errorInvalidCode), findsOneWidget);

    await tester.enterText(textField(0), '123456');
    await tester.tap(find.text(s.verifyButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);

    // Cuenta nueva: primeros pasos antes de Inicio; se saltan hasta el
    // final (asistente y datos básicos).
    expect(find.byType(OnboardingPage), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text(s.onboardingSkip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);
      await settle(tester);
    }
    await tester.tap(find.text(s.deviceLater));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);
    expect(find.textContaining('Carlos'), findsOneWidget);
  });
}
