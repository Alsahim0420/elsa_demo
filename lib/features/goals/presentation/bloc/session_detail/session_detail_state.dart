part of 'session_detail_bloc.dart';

enum SessionDetailStatus { loading, ready, failure }

enum SessionAction {
  none,
  marking,
  skipping,
  undoing,
  moving,
  sending,
  upgrading,
}

/// Aviso emergente tras una acción.
enum SessionNotice {
  none,
  markedDone,
  skipped,
  undone,
  moved,
  sent,

  /// «Error de envío» (ACT-005).
  sendFailed,
  premium,
}

final class SessionDetailState {
  const SessionDetailState({
    required this.now,
    this.sessionId = '',
    this.status = SessionDetailStatus.loading,
    this.session,
    this.tier = SubscriptionTier.free,
    this.mode = SessionMode.indoor,
    this.action = SessionAction.none,
    this.notice = SessionNotice.none,
    this.noticeId = 0,
    this.failure,
  });

  /// Hora de la última actualización (para la ventana de 72 h).
  final DateTime now;
  final String sessionId;
  final SessionDetailStatus status;
  final PlannedSession? session;
  final SubscriptionTier tier;
  final SessionMode mode;
  final SessionAction action;
  final SessionNotice notice;

  /// Sube con cada aviso para mostrarlo aunque se repita.
  final int noticeId;
  final Failure? failure;

  bool get isBusy => action != SessionAction.none;
  bool get isPremium => tier == SubscriptionTier.premium;
  bool get canUndo => session?.canUndo(now) ?? false;

  SessionDetailState copyWith({
    DateTime? now,
    String? sessionId,
    SessionDetailStatus? status,
    PlannedSession? Function()? session,
    SubscriptionTier? tier,
    SessionMode? mode,
    SessionAction? action,
    SessionNotice? notice,
    int? noticeId,
    Failure? Function()? failure,
  }) => SessionDetailState(
    now: now ?? this.now,
    sessionId: sessionId ?? this.sessionId,
    status: status ?? this.status,
    session: session != null ? session() : this.session,
    tier: tier ?? this.tier,
    mode: mode ?? this.mode,
    action: action ?? this.action,
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
    failure: failure != null ? failure() : this.failure,
  );
}
