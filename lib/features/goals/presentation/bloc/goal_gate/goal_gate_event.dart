part of 'goal_gate_bloc.dart';

sealed class GoalGateEvent {
  const GoalGateEvent();
}

/// Carga el catálogo completo.
final class GoalGateStarted extends GoalGateEvent {
  const GoalGateStarted();
}

/// «Buscar objetivos».
final class GoalGateQueryChanged extends GoalGateEvent {
  const GoalGateQueryChanged(this.query);
  final String query;
}

final class GoalGateGoalSelected extends GoalGateEvent {
  const GoalGateGoalSelected(this.goal);
  final Goal goal;
}

/// «Continuar» con el objetivo elegido.
final class GoalGateContinuePressed extends GoalGateEvent {
  const GoalGateContinuePressed();
}

/// «Crear «X»» (sin resultados): abre «Carrera nueva».
final class GoalGateCreateRequested extends GoalGateEvent {
  const GoalGateCreateRequested();
}

/// «Volver a la lista».
final class GoalGateBackToList extends GoalGateEvent {
  const GoalGateBackToList();
}

/// Una de «¿Es alguna de estas?».
final class GoalGateSuggestionChosen extends GoalGateEvent {
  const GoalGateSuggestionChosen(this.goal);
  final Goal goal;
}

final class GoalGateNameChanged extends GoalGateEvent {
  const GoalGateNameChanged(this.name);
  final String name;
}

final class GoalGateDateChanged extends GoalGateEvent {
  const GoalGateDateChanged(this.date);
  final DateTime date;
}

final class GoalGateDistanceChanged extends GoalGateEvent {
  const GoalGateDistanceChanged(this.text);
  final String text;
}

final class GoalGateCityChanged extends GoalGateEvent {
  const GoalGateCityChanged(this.city);
  final String city;
}

/// «Agregar la ruta (GPX)».
final class GoalGateGpxRequested extends GoalGateEvent {
  const GoalGateGpxRequested();
}

/// «Crear y elegir».
final class GoalGateCreateSubmitted extends GoalGateEvent {
  const GoalGateCreateSubmitted();
}
