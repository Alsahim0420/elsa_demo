import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/validators/auth_validators.dart';
import '../bloc/password_reset/password_reset_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_messages.dart';
import '../widgets/legal_links.dart';

/// ACC-005 / ACC-010 · Restablecer contraseña: «Pedir código» y «Código y
/// contraseña nueva». El éxito vuelve a Entrada con el aviso verde.
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key, this.args = const ResetPasswordArgs()});

  final ResetPasswordArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final bloc = sl<PasswordResetBloc>();
      if (args.email.isNotEmpty) bloc.add(ResetEmailChanged(args.email));
      return bloc;
    },
    child: ResetPasswordView(initialEmail: args.email),
  );
}

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _code = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  void _toLogin({bool passwordUpdated = false}) =>
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
        arguments: LoginArgs(passwordUpdated: passwordUpdated),
      );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PasswordResetBloc, PasswordResetState>(
      listenWhen: (a, b) =>
          a.status != b.status || (a.code.isNotEmpty && b.code.isEmpty),
      listener: (context, state) {
        if (state.status == ResetStatus.success) {
          _toLogin(passwordUpdated: true);
        } else if (state.code.isEmpty) {
          _code.clear();
        }
      },
      builder: (context, state) => state.step == ResetStep.request
          ? _request(context, state)
          : _confirm(context, state),
    );
  }

  Widget _request(BuildContext context, PasswordResetState state) {
    final s = context.strings;
    final bloc = context.read<PasswordResetBloc>();
    return AuthLayout(
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        const AuthHeader(),
        AuthTitle(title: s.resetTitle, subtitle: s.resetRequestSubtitle),
        if (state.failure case final failure?)
          ElsaNotice(
            message: s.failureMessage(failure),
            kind: ElsaNoticeKind.danger,
          ),
        ElsaTextField(
          controller: _email,
          label: s.emailLabel,
          placeholder: s.emailPlaceholder,
          errorText: s.validationMessage(state.emailError),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.send,
          autofillHints: const [AutofillHints.email],
          onChanged: (v) => bloc.add(ResetEmailChanged(v)),
          onSubmitted: (_) => bloc.add(const ResetCodeRequested()),
        ),
        ElsaButton(
          label: s.resetSendCode,
          expand: true,
          loading: state.isSubmitting,
          onPressed: () => bloc.add(const ResetCodeRequested()),
        ),
        AuthFooterPrompt(
          prompt: s.alreadyHaveAccount,
          action: s.signInLink,
          onPressed: _toLogin,
        ),
      ],
    );
  }

  Widget _confirm(BuildContext context, PasswordResetState state) {
    final s = context.strings;
    final bloc = context.read<PasswordResetBloc>();
    final failure = state.failure;
    return AuthLayout(
      onBack: () => bloc.add(const ResetBackPressed()),
      children: [
        const AuthHeader(),
        AuthTitle(title: s.resetTitle, subtitle: s.resetConfirmSubtitle),
        failure == null
            ? ElsaNotice(message: s.resetCodeSent, kind: ElsaNoticeKind.success)
            : ElsaNotice(
                message: s.failureMessage(failure),
                kind: ElsaNoticeKind.danger,
              ),
        AutofillGroup(
          child: AuthGap(
            children: [
              ElsaTextField(
                controller: _code,
                label: s.resetCodeLabel,
                placeholder: s.codePlaceholder,
                errorText: s.validationMessage(state.codeError),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(AuthValidators.codeLength),
                ],
                onChanged: (v) => bloc.add(ResetCodeChanged(v)),
              ),
              Center(
                child: ElsaButton(
                  label: s.resetResendCode,
                  variant: ElsaButtonVariant.text,
                  loading: state.resending,
                  onPressed: () => bloc.add(const ResetCodeResent()),
                ),
              ),
              ElsaTextField.password(
                label: s.newPasswordLabel,
                placeholder: s.passwordPlaceholder,
                errorText: s.validationMessage(state.newPasswordError),
                textInputAction: TextInputAction.next,
                onChanged: (v) => bloc.add(ResetNewPasswordChanged(v)),
              ),
              ElsaTextField.password(
                label: s.confirmPasswordLabel,
                placeholder: s.passwordPlaceholder,
                errorText: s.validationMessage(state.confirmPasswordError),
                textInputAction: TextInputAction.done,
                onChanged: (v) => bloc.add(ResetConfirmPasswordChanged(v)),
                onSubmitted: (_) => bloc.add(const ResetSubmitted()),
              ),
            ],
          ),
        ),
        ElsaButton(
          label: s.resetButton,
          expand: true,
          loading: state.isSubmitting,
          onPressed: () => bloc.add(const ResetSubmitted()),
        ),
        Center(
          child: ElsaButton(
            label: s.resetCancel,
            variant: ElsaButtonVariant.text,
            onPressed: _toLogin,
          ),
        ),
      ],
    );
  }
}
