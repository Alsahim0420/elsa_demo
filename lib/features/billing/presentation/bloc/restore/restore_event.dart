part of 'restore_bloc.dart';

sealed class RestoreEvent {
  const RestoreEvent();
}

final class RestoreRequested extends RestoreEvent {
  const RestoreRequested();
}
