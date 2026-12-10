import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/app/router/app_routes.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/auth/domain/entities/social_provider.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/login_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_helpers.dart';

const s = AppStringsEs();

void main() {
  setUp(initTestDependencies);

  testWidgets('muestra la pantalla «Vacío» del diseño', (tester) async {
    await pumpAuthPage(tester, const LoginPage());

    expect(find.text(s.brandName), findsOneWidget);
    expect(find.text(s.brandTagline), findsOneWidget);
    expect(find.text(s.loginTitle), findsOneWidget);
    expect(find.text(s.loginSubtitle), findsOneWidget);
    expect(find.text(s.continueWithGoogle), findsOneWidget);
    expect(find.text(s.continueWithApple), findsOneWidget);
    expect(find.text(s.orWithEmail), findsOneWidget);
    expect(find.text('EMAIL'), findsOneWidget);
    expect(find.text('CONTRASEÑA'), findsOneWidget);
    expect(find.text(s.forgotPassword), findsOneWidget);
    expect(find.text(s.loginButton), findsOneWidget);
    expect(find.text(s.signUpLink), findsOneWidget);
    expect(find.text(s.loginLegalPrefix), findsOneWidget);
    expect(find.byType(ElsaNotice), findsNothing);
  });

  testWidgets('«Parcial»: sin Apple solo aparece Google', (tester) async {
    await initTestDependencies(providers: [SocialProvider.google]);
    await pumpAuthPage(tester, const LoginPage());

    expect(find.text(s.continueWithGoogle), findsOneWidget);
    expect(find.text(s.continueWithApple), findsNothing);
  });

  testWidgets('valida correo y contraseña al pulsar ENTRAR', (tester) async {
    await pumpAuthPage(tester, const LoginPage());

    // Sin errores antes del primer intento.
    expect(find.text(s.validationEmailEmpty), findsNothing);

    await tester.tap(find.text(s.loginButton));
    await settle(tester);
    expect(find.text(s.validationEmailEmpty), findsOneWidget);
    expect(find.text(s.validationPasswordEmpty), findsOneWidget);

    await tester.enterText(textField(0), 'laura@');
    await settle(tester);
    expect(find.text(s.validationEmailInvalid), findsOneWidget);

    // Se corrige en vivo después del primer intento.
    await tester.enterText(textField(0), 'laura.gomez@ejemplo.co');
    await tester.enterText(textField(1), 'elsa1234');
    await settle(tester);
    expect(find.text(s.validationEmailInvalid), findsNothing);
    expect(find.text(s.validationPasswordEmpty), findsNothing);
  });

  testWidgets('credenciales incorrectas muestran el aviso de error', (
    tester,
  ) async {
    await pumpAuthPage(tester, const LoginPage());
    await tester.enterText(textField(0), 'laura.gomez@ejemplo.co');
    await tester.enterText(textField(1), 'incorrecta');
    await tester.tap(find.text(s.loginButton));
    await settle(tester);

    expect(find.text(s.errorInvalidCredentials), findsOneWidget);
    // El formulario conserva lo escrito.
    expect(find.text('laura.gomez@ejemplo.co'), findsOneWidget);
  });

  testWidgets('«Error» y «Sin permiso» del diseño', (tester) async {
    await pumpAuthPage(tester, const LoginPage());
    await tester.enterText(textField(0), 'vencido@ejemplo.co');
    await tester.enterText(textField(1), 'x');
    await tester.tap(find.text(s.loginButton));
    await settle(tester);
    expect(find.text(s.errorExpired), findsOneWidget);

    await tester.enterText(textField(0), 'sinpermiso@ejemplo.co');
    await tester.tap(find.text(s.loginButton));
    await settle(tester);
    expect(find.text(s.errorForbidden), findsOneWidget);
    expect(find.text(s.retry), findsNothing);
  });

  testWidgets('«Sin conexión» ofrece Reintentar', (tester) async {
    await pumpAuthPage(tester, const LoginPage());
    await tester.enterText(textField(0), 'sinconexion@ejemplo.co');
    await tester.enterText(textField(1), 'x');
    await tester.tap(find.text(s.loginButton));
    await settle(tester);

    expect(find.text(s.errorGeneric), findsOneWidget);
    await tester.tap(find.text(s.retry));
    await settle(tester);
    expect(find.text(s.errorGeneric), findsOneWidget);
  });

  testWidgets('al volver de restablecer muestra el éxito', (tester) async {
    await pumpAuthPage(
      tester,
      const LoginPage(args: LoginArgs(passwordUpdated: true)),
    );
    expect(find.text(s.passwordUpdated), findsOneWidget);
  });

  testWidgets('flujo completo: sin sesión va a Entrada y al entrar, con '
      'pasos pendientes, a Primeros pasos', (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const ElsaApp(useGoogleFonts: false));
    await settle(tester);
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.enterText(textField(0), 'laura.gomez@ejemplo.co');
    await tester.enterText(textField(1), 'elsa1234');
    await tester.tap(find.text(s.loginButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);

    // Laura no tiene plan ni dispositivo: ve primero sus pasos pendientes.
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(HomeShellPage), findsNothing);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('«Hoja de términos» sobre Entrar y luego Inicio', (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const ElsaApp(useGoogleFonts: false));
    await settle(tester);

    await tester.enterText(textField(0), 'terminos@ejemplo.co');
    await tester.enterText(textField(1), 'x');
    await tester.tap(find.text(s.loginButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);

    expect(find.text(s.termsSheetTitle), findsOneWidget);
    expect(find.byType(LoginPage), findsOneWidget);

    // Sin marcar la casilla: «Debes aceptar para continuar».
    await tester.tap(find.text(s.termsAcceptButton));
    await settle(tester);
    expect(find.text(s.validationTermsRequired), findsOneWidget);

    // El simulador falla el primer guardado.
    await tester.tap(find.text(s.acceptTermsLabel));
    await tester.tap(find.text(s.termsAcceptButton));
    await settle(tester);
    expect(find.text(s.termsSaveError), findsOneWidget);

    await tester.tap(find.text(s.retry));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(find.text(s.termsSheetTitle), findsNothing);
    expect(find.byType(HomeShellPage), findsOneWidget);
  });

  testWidgets('una ruta protegida sin sesión redirige a Entrada', (
    tester,
  ) async {
    useTallScreen(tester);
    await tester.pumpWidget(
      const ElsaApp(useGoogleFonts: false, initialRoute: AppRoutes.home),
    );
    await settle(tester);
    expect(find.byType(HomeShellPage), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
