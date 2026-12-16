part of 'notifications_inbox_bloc.dart';

enum InboxStatus { loading, ready, failure }

/// Avisos de la bandeja (propuestos).
enum InboxNotice {
  deleted,
  deleteFailed,
  markAllFailed,
  actionFailed,
  readFailed,
}

final class NotificationsInboxState {
  const NotificationsInboxState({
    this.status = InboxStatus.loading,
    this.items = const [],
    this.cursor,
    this.offline = false,
    this.loadingMore = false,
    this.moreFailed = false,
    this.answering = const {},
    this.deleted,
    this.notice,
    this.noticeId = 0,
  });

  final InboxStatus status;
  final List<AppNotification> items;
  final String? cursor;

  /// El fallo de la primera carga fue por no tener señal.
  final bool offline;
  final bool loadingMore;
  final bool moreFailed;

  /// Con Aceptar / Rechazar en camino.
  final Set<String> answering;

  /// La última borrada (para «Deshacer»).
  final AppNotification? deleted;
  final InboxNotice? notice;
  final int noticeId;

  bool get hasMore => cursor != null;
  bool get anyUnread => items.any((n) => !n.read);

  AppNotification? find(String id) {
    for (final n in items) {
      if (n.id == id) return n;
    }
    return null;
  }

  NotificationsInboxState copyWith({
    InboxStatus? status,
    List<AppNotification>? items,
    String? Function()? cursor,
    bool? offline,
    bool? loadingMore,
    bool? moreFailed,
    Set<String>? answering,
    AppNotification? Function()? deleted,
    InboxNotice? notice,
    int? noticeId,
  }) => NotificationsInboxState(
    status: status ?? this.status,
    items: items ?? this.items,
    cursor: cursor != null ? cursor() : this.cursor,
    offline: offline ?? this.offline,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
    answering: answering ?? this.answering,
    deleted: deleted != null ? deleted() : this.deleted,
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
  );
}
