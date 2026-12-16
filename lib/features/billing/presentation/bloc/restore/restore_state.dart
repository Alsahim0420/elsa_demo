part of 'restore_bloc.dart';

enum RestoreStatus { idle, running, restored, nothing, failure }

final class RestoreState {
  const RestoreState({this.status = RestoreStatus.idle});

  final RestoreStatus status;

  RestoreState copyWith({RestoreStatus? status}) =>
      RestoreState(status: status ?? this.status);
}
