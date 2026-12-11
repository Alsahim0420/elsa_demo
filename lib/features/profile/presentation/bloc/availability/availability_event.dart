part of 'availability_bloc.dart';

sealed class AvailabilityEvent {
  const AvailabilityEvent();
}

final class AvailabilityStarted extends AvailabilityEvent {
  const AvailabilityStarted();
}

/// Tocó el chip Mañana, Tarde o Noche de un día (0 = lunes).
final class AvailabilitySlotToggled extends AvailabilityEvent {
  const AvailabilitySlotToggled(this.day, this.slot);
  final int day;
  final DaySlot slot;
}

/// Escribió las horas máximas («MÁX.») de un día.
final class AvailabilityHoursChanged extends AvailabilityEvent {
  const AvailabilityHoursChanged(this.day, this.hours);
  final int day;
  final String hours;
}

final class AvailabilitySubmitted extends AvailabilityEvent {
  const AvailabilitySubmitted();
}
