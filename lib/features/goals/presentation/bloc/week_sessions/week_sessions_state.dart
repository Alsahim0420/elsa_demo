part of 'week_sessions_bloc.dart';

enum WeekSessionsStatus { loading, ready, failure }

final class WeekSessionsState {
  const WeekSessionsState({
    this.status = WeekSessionsStatus.loading,
    this.sessions = const [],
  });

  final WeekSessionsStatus status;
  final List<PlannedSession> sessions;

  WeekSessionsState copyWith({
    WeekSessionsStatus? status,
    List<PlannedSession>? sessions,
  }) => WeekSessionsState(
    status: status ?? this.status,
    sessions: sessions ?? this.sessions,
  );
}
