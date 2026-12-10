import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/register/register_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_messages.dart';
import '../widgets/legal_links.dart';
import '../widgets/social_buttons.dart';

/// ACC-003 / ACC-008 · Crear cuenta.
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key, this.args = const RegisterArgs()});

  final RegisterArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<RegisterBloc>()
          ..add(RegisterStarted(referralCode: args.referralCode)),
    child: const RegisterView(),
  );
}

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<RegisterBloc>();
    // Al crear la cuenta, la redirección lleva a «Verifica tu cuenta».
    return BlocBuilder<RegisterBloc, RegisterState>(
      builder: (context, state) {
        final busy = state.isSubmitting;
        final referral = state.referral;
        return AuthLayout(
          children: [
            const AuthHeader(),
            AuthTitle(title: s.registerTitle, subtitle: s.registerSubtitle),
            if (state.failure case final failure?)
              ElsaNotice(
                message: s.failureMessage(failure),
                kind: ElsaNoticeKind.danger,
              ),
            SocialButtons(
              providers: state.providers,
              loadingProvider: state.submittingProvider,
              enabled: !busy,
              onPressed: (p) => bloc.add(RegisterWithProviderPressed(p)),
            ),
            AutofillGroup(
              child: AuthGap(
                children: [
                  ElsaTextField(
                    label: s.fullNameLabel,
                    placeholder: s.fullNamePlaceholder,
                    errorText: s.validationMessage(state.nameError),
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    onChanged: (v) => bloc.add(RegisterNameChanged(v)),
                  ),
                  ElsaTextField(
                    label: s.emailLabel,
                    placeholder: s.emailPlaceholder,
                    errorText: s.validationMessage(state.emailError),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    onChanged: (v) => bloc.add(RegisterEmailChanged(v)),
                  ),
                  ElsaTextField.password(
                    label: s.passwordLabel,
                    placeholder: s.passwordPlaceholder,
                    errorText: s.validationMessage(state.passwordError),
                    textInputAction: TextInputAction.done,
                    onChanged: (v) => bloc.add(RegisterPasswordChanged(v)),
                  ),
                  TermsCheckbox(
                    value: state.termsAccepted,
                    errorText: s.validationMessage(state.termsError),
                    onChanged: busy
                        ? null
                        : (v) => bloc.add(RegisterTermsToggled(v)),
                  ),
                ],
              ),
            ),
            ElsaButton(
              label: s.registerButton,
              variant: ElsaButtonVariant.outlineNeutral,
              expand: true,
              loading: busy && state.submittingProvider == null,
              onPressed: busy
                  ? null
                  : () => bloc.add(const RegisterSubmitted()),
            ),
            AuthFooterPrompt(
              prompt: s.alreadyHaveAccount,
              action: s.signInLink,
              onPressed: () =>
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false),
            ),
            if (referral != null)
              ElsaHighlightNotice(
                title: s.referralTitle(referral.inviterName),
                message: s.referralMessage(referral.code, referral.inviterName),
              ),
          ],
        );
      },
    );
  }
}
