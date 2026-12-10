part of 'getting_started_bloc.dart';

final class GettingStartedState {
  const GettingStartedState({
    this.ready = false,
    this.completed = const {},
    this.expanded = false,
    this.hidden = false,
  });

  /// Ya se cargó el progreso.
  final bool ready;
  final Set<GettingStartedStep> completed;
  final bool expanded;
  final bool hidden;

  int get total => GettingStartedStep.values.length;
  int get doneCount => completed.length;

  /// Con todo hecho, la tarjeta ya no se muestra.
  bool get allDone => doneCount == total;

  GettingStartedState copyWith({
    bool? ready,
    Set<GettingStartedStep>? completed,
    bool? expanded,
    bool? hidden,
  }) => GettingStartedState(
    ready: ready ?? this.ready,
    completed: completed ?? this.completed,
    expanded: expanded ?? this.expanded,
    hidden: hidden ?? this.hidden,
  );
}
