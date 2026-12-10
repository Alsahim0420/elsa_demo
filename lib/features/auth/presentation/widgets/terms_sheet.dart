import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/terms/terms_bloc.dart';
import 'auth_messages.dart';
import 'legal_links.dart';

/// ACC-007 / ACC-011 · Hoja de términos (sobre Entrar o sobre Inicio).
///
/// No se puede cerrar sin aceptar. Al guardar, la sesión pasa a completa:
/// `ElsaApp` cierra la hoja y la redirección lleva a Inicio.
Future<void> showTermsSheet(BuildContext context) => showElsaSheet<void>(
  context: context,
  dismissible: false,
  builder: (_) =>
      BlocProvider(create: (_) => sl<TermsBloc>(), child: const TermsSheet()),
);

class TermsSheet extends StatelessWidget {
  const TermsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocBuilder<TermsBloc, TermsState>(
      builder: (context, state) {
        final bloc = context.read<TermsBloc>();
        return ElsaSheet(
          title: s.termsSheetTitle,
          message: s.termsSheetMessage,
          children: [
            TermsCheckbox(
              value: state.accepted,
              errorText: s.validationMessage(state.acceptError),
              onChanged: state.isSubmitting
                  ? null
                  : (v) => bloc.add(TermsToggled(v)),
            ),
            if (state.saveFailed)
              ElsaNotice(
                message: s.termsSaveError,
                kind: ElsaNoticeKind.danger,
              ),
            ElsaButton(
              label: state.saveFailed ? s.retry : s.termsAcceptButton,
              expand: true,
              loading: state.isSubmitting,
              onPressed: () => bloc.add(const TermsSubmitted()),
            ),
          ],
        );
      },
    );
  }
}
