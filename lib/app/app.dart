import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/di/injection_container.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/theme.dart';
import '../features/auth/domain/entities/auth_session.dart';
import '../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../features/auth/presentation/widgets/terms_sheet.dart';
import 'router/app_router.dart';
import 'router/app_routes.dart';
import 'router/auth_redirect.dart';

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
  late final _router = AppRouter(
    status: () => _auth.state.status,
    onToggleTheme: _toggleTheme,
  );
  bool _termsSheetOpen = false;

  void _toggleTheme() => setState(() {
    _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  });

  /// Redirige cuando cambia la sesión y abre o cierra la hoja de términos.
  void _onAuthChanged(BuildContext context, AuthState state) {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;

    if (_termsSheetOpen && state.status != AuthStatus.termsPending) {
      navigator.pop();
    }
    final location = _observer.current ?? AppRoutes.splash;
    final target = authRedirect(state.status, location);
    if (target != null) {
      navigator.pushNamedAndRemoveUntil(target, (_) => false);
    }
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
    return BlocProvider.value(
      value: _auth,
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
        builder: (context, child) => BlocListener<AuthBloc, AuthState>(
          listenWhen: (a, b) => a.status != b.status,
          listener: _onAuthChanged,
          child: child!,
        ),
      ),
    );
  }
}
