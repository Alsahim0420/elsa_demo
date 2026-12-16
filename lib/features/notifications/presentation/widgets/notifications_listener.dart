import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/services/notification_router.dart';
import '../bloc/notifications/notifications_bloc.dart';
import 'notification_permission_sheet.dart';
import 'notification_routes.dart';
import 'notification_texts.dart';

/// En `HomeShellPage`: el aviso al llegar una notificación con la app
/// abierta (propuesto) y «Activar notificaciones» con la primera actividad
/// (NOT-001).
class NotificationsListener extends StatelessWidget {
  const NotificationsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<NotificationsBloc, NotificationsState>(
        listenWhen: (a, b) => a.alertId != b.alertId && b.alert != null,
        listener: (context, state) {
          final s = context.strings;
          final n = state.alert!;
          final bloc = context.read<NotificationsBloc>();
          final navigator = Navigator.of(context, rootNavigator: true);
          showElsaInAppNotice(
            context,
            title: s.notificationTitle(n),
            body: s.notificationBody(n, DateTime.now()),
            closeLabel: s.close,
            onTap: () {
              bloc.add(NotificationOpened(n.id));
              openNotificationDestination(
                navigator,
                NotificationRouter.resolve(n),
              );
            },
          );
        },
      ),
      BlocListener<NotificationsBloc, NotificationsState>(
        listenWhen: (a, b) => a.offerId != b.offerId,
        listener: (context, _) => showNotificationPermissionSheet(context),
      ),
    ],
    child: child,
  );
}
