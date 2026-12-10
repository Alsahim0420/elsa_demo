import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_auth_remote_data_source.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_social_auth_data_source.dart';
import 'package:app_elsa_360/features/auth/domain/entities/auth_failure.dart';
import 'package:app_elsa_360/features/auth/domain/entities/auth_session.dart';
import 'package:app_elsa_360/features/auth/domain/entities/social_provider.dart';
import 'package:app_elsa_360/features/auth/domain/usecases/sign_up.dart';
import 'package:app_elsa_360/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:app_elsa_360/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:app_elsa_360/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:app_elsa_360/features/auth/presentation/bloc/terms/terms_bloc.dart';
import 'package:app_elsa_360/features/auth/presentation/bloc/verify_account/verify_account_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Espera a que [bloc] emita un estado que cumpla [test].
Future<S> until<S>(Stream<S> stream, bool Function(S) test) =>
    stream.firstWhere(test).timeout(const Duration(seconds: 2));

void main() {
  setUp(
    () => initDependencies(
      authRemote: FakeAuthRemoteDataSource(latency: Duration.zero),
      socialAuth: const FakeSocialAuthDataSource(latency: Duration.zero),
    ),
  );

  group('AuthBloc', () {
    test('arranca desconocido y restaura «sin sesión»', () async {
      final auth = sl<AuthBloc>();
      expect(auth.state.status, AuthStatus.unknown);
      auth.add(const AuthStarted());
      final s = await until(auth.stream, (s) => s.status != AuthStatus.unknown);
      expect(s.status, AuthStatus.unauthenticated);
      expect(s.user, isNull);
    });

    test('sigue la sesión: entrar con correo y salir', () async {
      final auth = sl<AuthBloc>();
      final login = sl<LoginBloc>();
      final authenticated = until(
        auth.stream,
        (s) => s.status == AuthStatus.authenticated,
      );
      final success = until(
        login.stream,
        (s) => s.status == LoginStatus.success,
      );
      login
        ..add(const LoginEmailChanged('laura.gomez@ejemplo.co'))
        ..add(const LoginPasswordChanged('elsa1234'))
        ..add(const LoginSubmitted());

      expect((await authenticated).user?.firstName, 'Laura');
      expect((await success).isLoading, isTrue);

      auth.add(const AuthSignOutRequested());
      final out = await until(
        auth.stream,
        (s) => s.status == AuthStatus.unauthenticated,
      );
      expect(out.user, isNull);
      await login.close();
    });

    test('cuenta desactivada → reactivar', () async {
      final auth = sl<AuthBloc>();
      sl<LoginBloc>()
        ..add(const LoginEmailChanged('desactivada@ejemplo.co'))
        ..add(const LoginPasswordChanged('x'))
        ..add(const LoginSubmitted());
      final off = await until(
        auth.stream,
        (s) => s.status == AuthStatus.deactivated,
      );
      expect(off.reactivableUntil, DateTime(2027, 1, 6));

      auth.add(const AuthReactivateRequested());
      await until(auth.stream, (s) => s.status == AuthStatus.authenticated);
    });

    test(
      'términos pendientes: el primer guardado falla, reintentar acepta',
      () async {
        final auth = sl<AuthBloc>();
        sl<LoginBloc>()
          ..add(const LoginEmailChanged('terminos@ejemplo.co'))
          ..add(const LoginPasswordChanged('x'))
          ..add(const LoginSubmitted());
        await until(auth.stream, (s) => s.status == AuthStatus.termsPending);

        final terms = sl<TermsBloc>()..add(const TermsSubmitted());
        final notAccepted = await until(terms.stream, (s) => s.showErrors);
        expect(notAccepted.acceptError, isNotNull);

        terms
          ..add(const TermsToggled(true))
          ..add(const TermsSubmitted());
        final failed = await until(terms.stream, (s) => s.saveFailed);
        expect(failed.failure, const AuthFailure(AuthFailureType.network));

        terms.add(const TermsSubmitted());
        await until(auth.stream, (s) => s.status == AuthStatus.authenticated);
        await terms.close();
      },
    );
  });

  test('AuthBloc creado tarde parte de la sesión ya publicada', () async {
    await sl<SignUp>()(
      const SignUpParams(
        name: 'Laura Gómez',
        email: 'laura.g@ejemplo.co',
        password: 'elsa1234',
      ),
    );
    final auth = sl<AuthBloc>();
    final s = await until(
      auth.stream,
      (s) => s.status == AuthStatus.pendingVerification,
    );
    expect(s.pendingEmail, 'laura.g@ejemplo.co');
  });

  group('LoginBloc', () {
    test('no envía con el formulario inválido y muestra errores', () async {
      final login = sl<LoginBloc>()..add(const LoginSubmitted());
      final s = await until(login.stream, (s) => s.showErrors);
      expect(s.status, LoginStatus.initial);
      expect(s.emailError, isNotNull);
      expect(s.passwordError, isNotNull);
      await login.close();
    });

    test('credenciales incorrectas → fallo y vuelve el formulario', () async {
      final login = sl<LoginBloc>()
        ..add(const LoginEmailChanged('laura.gomez@ejemplo.co'))
        ..add(const LoginPasswordChanged('mala'))
        ..add(const LoginSubmitted());
      final s = await until(
        login.stream,
        (s) => s.status == LoginStatus.failure,
      );
      expect(s.failure?.type, AuthFailureType.invalidCredentials);
      expect(s.isLoading, isFalse);

      // Escribir de nuevo limpia el error.
      login.add(const LoginPasswordChanged('elsa'));
      expect((await login.stream.first).failure, isNull);
      await login.close();
    });

    test('sin conexión → Reintentar repite el último intento', () async {
      final login = sl<LoginBloc>()
        ..add(const LoginEmailChanged('sinconexion@ejemplo.co'))
        ..add(const LoginPasswordChanged('x'))
        ..add(const LoginSubmitted());
      await until(login.stream, (s) => s.status == LoginStatus.failure);

      final states = <LoginStatus>[];
      final sub = login.stream.listen((s) => states.add(s.status));
      final again = until(login.stream, (s) => s.status == LoginStatus.failure);
      login.add(const LoginRetried());
      expect((await again).failure?.type, AuthFailureType.network);
      expect(states, [LoginStatus.submitting, LoginStatus.failure]);
      await sub.cancel();
      await login.close();
    });

    test('estado «Parcial»: solo los proveedores disponibles', () async {
      await initDependencies(
        authRemote: FakeAuthRemoteDataSource(latency: Duration.zero),
        socialAuth: const FakeSocialAuthDataSource(
          availableProviders: [SocialProvider.google],
          latency: Duration.zero,
        ),
      );
      expect(sl<LoginBloc>().state.providers, [SocialProvider.google]);
    });
  });

  group('RegisterBloc y VerifyAccountBloc', () {
    test('registro → verificación pendiente → código válido', () async {
      final auth = sl<AuthBloc>();
      sl<RegisterBloc>()
        ..add(const RegisterNameChanged('Carlos Rueda'))
        ..add(const RegisterEmailChanged('carlos@ejemplo.co'))
        ..add(const RegisterPasswordChanged('elsa1234'))
        ..add(const RegisterTermsToggled(true))
        ..add(const RegisterSubmitted());
      final pending = await until(
        auth.stream,
        (s) => s.status == AuthStatus.pendingVerification,
      );
      expect(pending.pendingEmail, 'carlos@ejemplo.co');

      final verify = sl<VerifyAccountBloc>()
        ..add(const VerifyCodeChanged('000000'))
        ..add(const VerifySubmitted());
      final wrong = await until(
        verify.stream,
        (s) => s.status == VerifyStatus.failure,
      );
      expect((wrong.failure as AuthFailure).type, AuthFailureType.invalidCode);

      verify
        ..add(const VerifyCodeChanged('123456'))
        ..add(const VerifySubmitted());
      await until(auth.stream, (s) => s.status == AuthStatus.authenticated);
      await verify.close();
    });

    test('sin aceptar términos no se envía («Falta aceptar»)', () async {
      final register = sl<RegisterBloc>()
        ..add(const RegisterNameChanged('Carlos Rueda'))
        ..add(const RegisterEmailChanged('carlos@ejemplo.co'))
        ..add(const RegisterPasswordChanged('elsa1234'))
        ..add(const RegisterSubmitted());
      final s = await until(register.stream, (s) => s.showErrors);
      expect(s.termsError, isNotNull);
      expect(s.status, RegisterStatus.initial);
      await register.close();
    });

    test('reenvío del código con cuenta atrás', () async {
      await initDependencies(
        authRemote: FakeAuthRemoteDataSource(
          latency: Duration.zero,
          resendCooldown: const Duration(seconds: 3),
        ),
      );
      final verify = VerifyAccountBloc(
        verifyEmail: sl(),
        resendVerificationCode: sl(),
        tick: const Duration(milliseconds: 10),
      )..add(const VerifyResendRequested());
      expect((await until(verify.stream, (s) => s.resendIn == 3)).resendIn, 3);
      await until(verify.stream, (s) => s.resendIn == 0);
      await verify.close();
    });
  });
}
