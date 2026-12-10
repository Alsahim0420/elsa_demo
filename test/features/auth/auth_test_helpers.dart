import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_auth_remote_data_source.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_social_auth_data_source.dart';
import 'package:app_elsa_360/features/auth/domain/entities/social_provider.dart';
import 'package:app_elsa_360/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Dependencias simuladas sin latencia.
Future<void> initTestDependencies({
  List<SocialProvider> providers = SocialProvider.values,
}) => initDependencies(
  authRemote: FakeAuthRemoteDataSource(latency: Duration.zero),
  socialAuth: FakeSocialAuthDataSource(
    availableProviders: providers,
    latency: Duration.zero,
  ),
);

/// Pantalla alta para que el formulario entero quepa sin desplazar.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Monta una página de acceso suelta, con tema y el `AuthBloc` global.
Future<void> pumpAuthPage(WidgetTester tester, Widget page) async {
  useTallScreen(tester);
  await tester.pumpWidget(
    BlocProvider.value(
      value: sl<AuthBloc>(),
      child: MaterialApp(
        theme: ElsaTheme.dark(useGoogleFonts: false),
        home: page,
      ),
    ),
  );
}

/// Campo de texto número [index] (en orden de aparición).
Finder textField(int index) => find.byType(TextField).at(index);

/// Deja correr el bloc y la animación unos fotogramas (el anillo de carga es
/// infinito: no se puede usar `pumpAndSettle`).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
