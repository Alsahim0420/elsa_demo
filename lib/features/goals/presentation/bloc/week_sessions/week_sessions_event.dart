part of 'week_sessions_bloc.dart';

sealed class WeekSessionsEvent {
  const WeekSessionsEvent();
}

/// Carga (o recarga al volver de una sesión).
final class WeekSessionsRequested extends WeekSessionsEvent {
  const WeekSessionsRequested();
}
