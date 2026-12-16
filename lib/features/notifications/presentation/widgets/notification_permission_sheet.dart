import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/notification_permission/notification_permission_bloc.dart';

/// Abre «Activar notificaciones» (NOT-001).
Future<void> showNotificationPermissionSheet(BuildContext context) =>
    showElsaSheet(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) =>
            sl<NotificationPermissionBloc>()..add(const PermissionStarted()),
        child: const NotificationPermissionSheet(),
      ),
    );

/// `NOT-001 · Hoja de activación de push`: Bell, «Activar notificaciones»,
/// el texto y el botón. Si se concede se cierra; si el sistema lo niega
/// sale el aviso «No pudimos activar…» (Error al activar) y no se vuelve a
/// pedir: el botón queda para cuando la persona lo active en Ajustes.
class NotificationPermissionSheet extends StatelessWidget {
  const NotificationPermissionSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocConsumer<
      NotificationPermissionBloc,
      NotificationPermissionState
    >(
      listenWhen: (a, b) => a.resultId != b.resultId && b.granted,
      listener: (context, _) {
        final navigator = Navigator.of(context);
        showElsaToast(context, message: s.pushGranted);
        navigator.pop();
      },
      builder: (context, state) => ElsaHeaderSheet(
        header: ElsaSheetHeader(
          title: s.pushTitle,
          icon: ElsaIcons.bell,
          closeLabel: s.close,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.pushBody,
              style: context.elsaText.bodySm.copyWith(
                color: context.elsaColors.textSecondary,
              ),
            ),
            if (state.failed) ...[
              const SizedBox(height: ElsaSpace.space4),
              ElsaNotice(message: s.pushError, kind: ElsaNoticeKind.danger),
            ],
            const SizedBox(height: ElsaSpace.space4),
            ElsaButton(
              label: s.pushTitle,
              expand: true,
              loading: state.requesting,
              // Denegado: el sistema ya no lo muestra; se explica cómo.
              onPressed: state.denied
                  ? null
                  : () => context.read<NotificationPermissionBloc>().add(
                      const PermissionRequested(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
