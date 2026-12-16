import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/services/notification_grouping.dart';
import '../../domain/services/notification_router.dart';
import '../bloc/notifications/notifications_bloc.dart';
import '../bloc/notifications_inbox/notifications_inbox_bloc.dart';
import 'notification_routes.dart';
import 'notification_texts.dart';

/// Abre la bandeja (NOT-005 · Campana y bandeja) desde la campana.
Future<void> showNotificationsSheet(BuildContext context) => showElsaSheet(
  context: context,
  builder: (_) => BlocProvider(
    create: (_) => sl<NotificationsInboxBloc>()..add(const InboxStarted()),
    child: const NotificationsSheet(),
  ),
);

/// `NOT-005`: «Notificaciones», «Marcar todas» (solo con alguna sin leer) y
/// la lista. Propuesto: agrupar por día, deslizar para borrar, «Aceptada» /
/// «Rechazada», esqueleto, vacío, error, sin conexión y «cargar más».
class NotificationsSheet extends StatelessWidget {
  const NotificationsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<NotificationsInboxBloc>();
    final unread = context.select((NotificationsBloc b) => b.state.unread);
    return BlocListener<NotificationsInboxBloc, NotificationsInboxState>(
      listenWhen: (a, b) => a.noticeId != b.noticeId && b.notice != null,
      listener: (context, state) {
        final notice = state.notice!;
        final deleted = notice == InboxNotice.deleted;
        showElsaToast(
          context,
          message: s.inboxNotice(notice),
          status: deleted ? ElsaStatus.success : ElsaStatus.danger,
          actionLabel: deleted ? s.undo : null,
          onAction: deleted ? () => bloc.add(const InboxUndoPressed()) : null,
        );
      },
      child: BlocBuilder<NotificationsInboxBloc, NotificationsInboxState>(
        builder: (context, state) {
          final canMarkAll =
              state.status == InboxStatus.ready &&
              (state.anyUnread || unread > 0);
          return ElsaHeaderSheet(
            scrollable: true,
            header: ElsaSheetHeader(
              title: s.notificationsTitle,
              closeLabel: s.close,
              actionLabel: canMarkAll ? s.notificationsMarkAll : null,
              onAction: () => bloc.add(const InboxMarkAllPressed()),
            ),
            body: _Body(state: state),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final NotificationsInboxState state;

  static const _padding = EdgeInsets.fromLTRB(
    ElsaSpace.space4,
    0,
    ElsaSpace.space4,
    ElsaSpace.space6,
  );

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<NotificationsInboxBloc>();
    switch (state.status) {
      case InboxStatus.loading:
        return const SingleChildScrollView(
          padding: _padding,
          child: Column(
            children: [
              ElsaSkeletonListItem(),
              SizedBox(height: ElsaSpace.space3),
              ElsaSkeletonListItem(),
              SizedBox(height: ElsaSpace.space3),
              ElsaSkeletonListItem(),
            ],
          ),
        );
      case InboxStatus.failure:
        return SingleChildScrollView(
          child: ElsaScreenState(
            kind: state.offline
                ? ElsaScreenStateKind.offline
                : ElsaScreenStateKind.error,
            title: s.notificationsError,
            message: state.offline
                ? s.notificationsOffline
                : s.notificationsErrorBody,
            actionLabel: s.retry,
            onAction: () => bloc.add(const InboxStarted()),
          ),
        );
      case InboxStatus.ready:
        break;
    }
    if (state.items.isEmpty && !state.hasMore) {
      return SingleChildScrollView(
        child: ElsaScreenState(
          kind: ElsaScreenStateKind.empty,
          icon: ElsaIcons.bell,
          title: s.notificationsEmptyTitle,
          message: s.notificationsEmptyBody,
        ),
      );
    }

    final now = DateTime.now();
    final rows = <Widget>[];
    for (final g in NotificationGrouping.group(state.items, now)) {
      rows.add(ElsaGroupHeader(label: s.notificationDay(g.day)));
      for (final n in g.items) {
        rows.add(_Item(notification: n, now: now));
      }
    }
    void more() => bloc.add(const InboxMoreRequested());
    if (state.moreFailed) {
      rows.add(
        ElsaListFooter.message(
          message: s.notificationsMoreError,
          actionLabel: s.retry,
          onAction: more,
        ),
      );
    } else if (state.hasMore) {
      rows.add(
        ElsaLoadMore(key: ValueKey('more-${state.cursor}'), onVisible: more),
      );
    }
    return ListView.builder(
      padding: _padding,
      shrinkWrap: true,
      itemCount: rows.length,
      itemBuilder: (_, i) => rows[i],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.notification, required this.now});

  final AppNotification notification;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final n = notification;
    final inbox = context.read<NotificationsInboxBloc>();
    final busy = context.select(
      (NotificationsInboxBloc b) => b.state.answering.contains(n.id),
    );
    final title = s.notificationTitle(n);

    void open() {
      context.read<NotificationsBloc>().add(NotificationOpened(n.id));
      final navigator = Navigator.of(context, rootNavigator: true);
      navigator.pop();
      openNotificationDestination(navigator, NotificationRouter.resolve(n));
    }

    return ElsaSwipeToDelete(
      key: ValueKey('swipe-${n.id}'),
      label: s.notificationDelete,
      onDelete: () => inbox.add(InboxDeletePressed(n.id)),
      child: ElsaNotificationItem(
        title: title,
        body: s.notificationBody(n, now),
        age: s.notificationAge(n, now),
        unread: !n.read,
        newLabel: s.notificationNew,
        unavailable: !n.target.available,
        status: s.notificationStatus(n),
        semanticLabel: n.read ? title : s.notificationUnreadLabel(title),
        onTap: open,
        actions: n.canAct
            ? ElsaNotificationActions(
                acceptLabel: s.notificationAccept,
                declineLabel: s.notificationDecline,
                onAccept: busy
                    ? null
                    : () => inbox.add(InboxActionPressed(n.id, accept: true)),
                onDecline: busy
                    ? null
                    : () => inbox.add(InboxActionPressed(n.id, accept: false)),
              )
            : null,
      ),
    );
  }
}
