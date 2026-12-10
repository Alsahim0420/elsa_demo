import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/validators/auth_validators.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/verify_account/verify_account_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_messages.dart';

/// ACC-004 / ACC-009 · Verifica tu cuenta.
class VerifyAccountPage extends StatelessWidget {
  const VerifyAccountPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<VerifyAccountBloc>(),
    child: const VerifyAccountView(),
  );
}

class VerifyAccountView extends StatefulWidget {
  const VerifyAccountView({super.key});

  @override
  State<VerifyAccountView> createState() => _VerifyAccountViewState();
}

class _VerifyAccountViewState extends State<VerifyAccountView> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = context.elsaColors;
    final email = context.select((AuthBloc b) => b.state.pendingEmail) ?? '';
    final bloc = context.read<VerifyAccountBloc>();

    return BlocConsumer<VerifyAccountBloc, VerifyAccountState>(
      // Al reenviar se limpia el código escrito.
      listenWhen: (a, b) => a.code.isNotEmpty && b.code.isEmpty,
      listener: (_, _) => _code.clear(),
      builder: (context, state) {
        final failure = state.failure;
        return AuthLayout(
          // «Volver» cancela el registro pendiente y lleva a Entrada.
          onBack: () =>
              context.read<AuthBloc>().add(const AuthSignOutRequested()),
          children: [
            const AuthHeader(),
            AuthTitle(title: s.verifyTitle, subtitle: s.verifySubtitle(email)),
            failure == null
                ? ElsaNotice(
                    message: s.verifyNotice,
                    kind: ElsaNoticeKind.success,
                  )
                : ElsaNotice(
                    message: s.failureMessage(failure),
                    kind: ElsaNoticeKind.danger,
                  ),
            ElsaTextField(
              controller: _code,
              label: s.verifyCodeLabel,
              placeholder: s.codePlaceholder,
              errorText: s.validationMessage(state.codeError),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(AuthValidators.codeLength),
              ],
              onChanged: (v) => bloc.add(VerifyCodeChanged(v)),
              onSubmitted: (_) => bloc.add(const VerifySubmitted()),
            ),
            ElsaButton(
              label: s.verifyButton,
              expand: true,
              loading: state.isSubmitting,
              onPressed: () => bloc.add(const VerifySubmitted()),
            ),
            // «Reenvío en espera»: pendiente de decisión de producto en
            // Penpot (sección 7); la cuenta atrás la marca el servidor.
            if (state.resendIn > 0)
              Row(
                children: [
                  ElsaButton(
                    label: s.verifyResend,
                    variant: ElsaButtonVariant.text,
                    onPressed: null,
                  ),
                  const SizedBox(width: ElsaSpace.space2),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        s.resendCountdown(state.resendIn),
                        style: context.elsaText.bodySm.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              Center(
                child: ElsaButton(
                  label: s.verifyResend,
                  variant: ElsaButtonVariant.text,
                  loading: state.resending,
                  onPressed: () => bloc.add(const VerifyResendRequested()),
                ),
              ),
          ],
        );
      },
    );
  }
}
