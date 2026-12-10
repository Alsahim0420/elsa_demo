import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/auth_failure.dart';
import '../bloc/login/login_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_loading_view.dart';
import '../widgets/auth_messages.dart';
import '../widgets/legal_links.dart';
import '../widgets/social_buttons.dart';

/// ACC-001 / ACC-002 · Entrada (pantalla principal del acceso).
class LoginPage extends StatelessWidget {
  const LoginPage({super.key, this.args = const LoginArgs()});

  final LoginArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<LoginBloc>(),
    child: LoginView(passwordUpdated: args.passwordUpdated),
  );
}

class LoginView extends StatefulWidget {
  const LoginView({super.key, this.passwordUpdated = false});

  final bool passwordUpdated;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // Los controladores sobreviven a la vista de carga: al volver de un error
  // los campos conservan lo escrito (como en «Sin conexión»).
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        final s = context.strings;
        if (state.isLoading) return AuthLoadingView(label: s.loginLoading);

        final bloc = context.read<LoginBloc>();
        final notice = _notice(context, state);
        return AuthLayout(
          children: [
            const AuthHeader(),
            AuthTitle(title: s.loginTitle, subtitle: s.loginSubtitle),
            ?notice,
            SocialButtons(
              providers: state.providers,
              onPressed: (p) => bloc.add(LoginWithProviderPressed(p)),
            ),
            AutofillGroup(
              child: AuthGap(
                children: [
                  ElsaTextField(
                    controller: _email,
                    label: s.emailLabel,
                    placeholder: s.emailPlaceholder,
                    errorText: s.validationMessage(state.emailError),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    onChanged: (v) => bloc.add(LoginEmailChanged(v)),
                  ),
                  ElsaTextField.password(
                    controller: _password,
                    label: s.passwordLabel,
                    placeholder: s.passwordPlaceholder,
                    errorText: s.validationMessage(state.passwordError),
                    textInputAction: TextInputAction.done,
                    onChanged: (v) => bloc.add(LoginPasswordChanged(v)),
                    onSubmitted: (_) => bloc.add(const LoginSubmitted()),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ElsaButton(
                      label: s.forgotPassword,
                      variant: ElsaButtonVariant.text,
                      onPressed: () => Navigator.of(context).pushNamed(
                        AppRoutes.resetPassword,
                        arguments: ResetPasswordArgs(email: state.email),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ElsaButton(
              label: s.loginButton,
              variant: ElsaButtonVariant.outlineNeutral,
              expand: true,
              onPressed: () => bloc.add(const LoginSubmitted()),
            ),
            AuthFooterPrompt(
              prompt: s.noAccount,
              action: s.signUpLink,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.register),
            ),
            const LoginLegalLine(),
          ],
        );
      },
    );
  }

  /// Aviso bajo el título: error del último intento o, al volver de
  /// restablecer la contraseña, el éxito.
  Widget? _notice(BuildContext context, LoginState state) {
    final s = context.strings;
    final failure = state.failure;
    if (failure == null) {
      if (!widget.passwordUpdated || state.lastAttempt != null) return null;
      return ElsaNotice(
        message: s.passwordUpdated,
        kind: ElsaNoticeKind.success,
      );
    }
    final message = ElsaNotice(
      message: s.failureMessage(failure),
      kind: ElsaNoticeKind.danger,
    );
    // «Sin conexión»: aviso + «Reintentar».
    if (failure.type == AuthFailureType.network ||
        failure.type == AuthFailureType.unknown) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          message,
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: s.retry,
            variant: ElsaButtonVariant.text,
            onPressed: () =>
                context.read<LoginBloc>().add(const LoginRetried()),
          ),
        ],
      );
    }
    return message;
  }
}
