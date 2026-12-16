import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/restore/restore_bloc.dart';

/// Restaurar suscripción de App Store o Google Play (PAG-017).
class RestorePage extends StatelessWidget {
  const RestorePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<RestoreBloc>(),
    child: const _RestoreView(),
  );
}

class _RestoreView extends StatelessWidget {
  const _RestoreView();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocBuilder<RestoreBloc, RestoreState>(
      builder: (context, state) {
        final bloc = context.read<RestoreBloc>();
        final running = state.status == RestoreStatus.running;
        final restored = state.status == RestoreStatus.restored;
        return ElsaPageScaffold(
          title: s.restoreTitle,
          actions: [
            ElsaButton(
              label: restored ? s.understood : s.restoreAction,
              expand: true,
              loading: running,
              onPressed: running
                  ? null
                  : restored
                  ? () => Navigator.of(context).pop()
                  : () => bloc.add(const RestoreRequested()),
            ),
          ],
          body: switch (state.status) {
            RestoreStatus.restored => ElsaScreenState(
              kind: ElsaScreenStateKind.success,
              title: s.restoreDone,
              message: '',
            ),
            RestoreStatus.nothing => ElsaScreenState(
              kind: ElsaScreenStateKind.empty,
              title: s.restoreHeadline,
              message: s.restoreNothing,
            ),
            RestoreStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.restoreHeadline,
              message: s.restoreError,
            ),
            _ => ElsaScreenState(
              kind: ElsaScreenStateKind.empty,
              title: s.restoreHeadline,
              message: s.restoreBody,
            ),
          },
        );
      },
    );
  }
}
