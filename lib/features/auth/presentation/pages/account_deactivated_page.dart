import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/auth/auth_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_messages.dart';

/// ACC-006 · Cuenta desactivada.
class AccountDeactivatedPage extends StatelessWidget {
  const AccountDeactivatedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final until = state.reactivableUntil;
        final bloc = context.read<AuthBloc>();
        return AuthLayout(
          children: [
            const AuthHeader(),
            AuthTitle(
              title: s.deactivatedTitle,
              subtitle: until == null ? '' : s.deactivatedMessage(until),
            ),
            if (state.failure case final failure?)
              ElsaNotice(
                message: s.failureMessage(failure),
                kind: ElsaNoticeKind.danger,
              ),
            ElsaButton(
              label: s.reactivateButton,
              expand: true,
              loading: state.busy,
              onPressed: () => bloc.add(const AuthReactivateRequested()),
            ),
            ElsaButton(
              label: s.exitButton,
              variant: ElsaButtonVariant.outlineNeutral,
              expand: true,
              onPressed: state.busy
                  ? null
                  : () => bloc.add(const AuthSignOutRequested()),
            ),
          ],
        );
      },
    );
  }
}
