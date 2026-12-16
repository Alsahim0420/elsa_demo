import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/di/injection_container.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/theme.dart';
import '../features/billing/presentation/bloc/entitlements/entitlements_bloc.dart';
import '../features/auth/domain/entities/auth_session.dart';
import '../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../features/auth/presentation/widgets/terms_sheet.dart';
import '../features/notifications/domain/services/notification_router.dart';
import '../features/notifications/domain/usecases/push.dart';
import '../features/notifications/presentation/bloc/notifications/notifications_bloc.dart';
import '../features/notifications/presentation/widgets/notification_routes.dart';
import '../features/onboarding/presentation/bloc/onboarding_gate/onboarding_gate_bloc.dart';
import 'router/app_redirect.dart';
import 'router/app_router.dart';
import 'router/app_routes.dart';

/// Oscuro por defecto: la app no sigue el tema del sistema; el claro solo
/// aparece si la persona lo elige con el botón de tema.
///
/// Requiere `initDependencies()` antes de construirse.
class ElsaApp extends StatefulWidget {
  const ElsaApp({
    super.key,
    this.useGoogleFonts = true,
    this.initialRoute = AppRoutes.splash,
  });

  /// `false` en tests, para no descargar fuentes.
  final bool useGoogleFonts;
  final String initialRoute;

  @override
  State<ElsaApp> createState() => _ElsaAppState();
}

class _ElsaAppState extends State<ElsaApp> {
  ThemeMode _mode = ThemeMode.dark;
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _observer = CurrentRouteObserver();
  late final AuthBloc _auth = sl<AuthBloc>()..add(const AuthStarted());
  late final OnboardingGateBloc _onboarding = sl<OnboardingGateBloc>();
  late final NotificationsBloc _notifications = sl<NotificationsBloc>()
    ..add(const NotificationsLaunched());
  late final EntitlementsBloc _entitlements = sl<EntitlementsBloc>();
  late final PendingDestination _pending = sl<PendingDestination>();
  late final _router = AppRouter(
    status: () => _auth.state.status,
    onboarding: () => _onboarding.state.stage,
    onToggleTheme: _toggleTheme,
  );
  bool _termsSheetOpen = false;

  void _toggleTheme() => setState(() {
    _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  });

  /// Persona cuyo onboarding se carga: con sesión (o solo faltando aceptar
  /// términos, porque ya ve Inicio).
  static String? _onboardingUser(AuthState state) => switch (state.status) {
    AuthStatus.authenticated || AuthStatus.termsPending => state.user?.id,
    _ => null,
  };

  /// Lleva a la ruta que corresponde a la sesión y al onboarding.
  void _redirect() {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    final location = _observer.current ?? AppRoutes.splash;
    final target = appRedirect(
      _auth.state.status,
      _onboarding.state.stage,
      location,
    );
    if (target != null) {
      navigator.pushNamedAndRemoveUntil(target, (_) => false);
    }
    // Una notificación tocada sin sesión: se abre al llegar a Inicio.
    if (canOpenDestination(_auth.state.status, _onboarding.state.stage)) {
      final pending = _pending.take();
      if (pending != null) openNotificationDestination(navigator, pending);
    }
  }

  /// Notificación tocada en el teléfono (push o recordatorio).
  void _onOpened(BuildContext context, NotificationsState state) {
    final navigator = _navigatorKey.currentState;
    final n = state.opened;
    if (navigator == null || n == null) return;
    final signedIn = canOpenDestination(
      _auth.state.status,
      _onboarding.state.stage,
    );
    switch (NotificationRouter.forLaunch(n, signedIn: signedIn)) {
      case GoNow(:final destination):
        _notifications.add(NotificationOpened(n.id));
        openNotificationDestination(navigator, destination);
      case GoAfterSignIn(:final destination):
        _pending.save(destination);
    }
  }

  /// Cuando cambia la sesión: carga el onboarding de la persona, redirige y
  /// abre o cierra la hoja de términos.
  void _onAuthChanged(BuildContext context, AuthState state) {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;

    _onboarding.add(
      OnboardingUserChanged(
        _onboardingUser(state),
        name: state.user?.name ?? '',
      ),
    );
    if (_termsSheetOpen && state.status != AuthStatus.termsPending) {
      navigator.pop();
    }
    _redirect();
    if (state.status == AuthStatus.termsPending && !_termsSheetOpen) {
      _termsSheetOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final overlay = navigator.overlay;
        if (overlay == null) return;
        showTermsSheet(overlay.context)
            .whenComplete(() => _termsSheetOpen = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _auth),
        BlocProvider.value(value: _onboarding),
        BlocProvider.value(value: _notifications),
        BlocProvider.value(value: _entitlements),
      ],
      child: MaterialApp(
        title: const AppStringsEs().appTitle,
        debugShowCheckedModeBanner: false,
        theme: ElsaTheme.light(useGoogleFonts: widget.useGoogleFonts),
        darkTheme: ElsaTheme.dark(useGoogleFonts: widget.useGoogleFonts),
        themeMode: _mode,
        navigatorKey: _navigatorKey,
        navigatorObservers: [_observer],
        initialRoute: widget.initialRoute,
        onGenerateRoute: _router.onGenerateRoute,
        builder: (context, child) => MultiBlocListener(
          listeners: [
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (a, b) =>
                  a.status != b.status || a.user?.id != b.user?.id,
              listener: _onAuthChanged,
            ),
            BlocListener<OnboardingGateBloc, OnboardingGateState>(
              listenWhen: (a, b) => a.stage != b.stage,
              listener: (_, _) => _redirect(),
            ),
            BlocListener<NotificationsBloc, NotificationsState>(
              listenWhen: (a, b) => a.openedId != b.openedId,
              listener: _onOpened,
            ),
          ],
          child: child!,
        ),
      ),
    );
  }
}
