part of 'availability_bloc.dart';

/// Un día tal como se edita: franjas y horas escritas («1,5»).
final class DayForm {
  const DayForm({this.slots = const {}, this.hours = ''});

  factory DayForm.of(DayAvailability d) => DayForm(
    slots: d.slots,
    hours: d.maxHours == null ? '' : _decimal(d.maxHours!),
  );

  final Set<DaySlot> slots;
  final String hours;

  static String _decimal(double v) => v == v.roundToDouble()
      ? v.round().toString()
      : v.toString().replaceAll('.', ',');

  bool get isBlank => slots.isEmpty && hours.trim().isEmpty;

  DayAvailability toEntity() =>
      DayAvailability(slots: slots, maxHours: Units.parseDecimal(hours));

  DayForm copyWith({Set<DaySlot>? slots, String? hours}) =>
      DayForm(slots: slots ?? this.slots, hours: hours ?? this.hours);

  @override
  bool operator ==(Object other) =>
      other is DayForm &&
      other.hours == hours &&
      other.slots.length == slots.length &&
      other.slots.containsAll(slots);

  @override
  int get hashCode => Object.hash(hours, Object.hashAllUnordered(slots));
}

final class AvailabilityState {
  const AvailabilityState({
    this.status = ProfileFormStatus.loading,
    this.initial = const [],
    this.days = const [],
    this.showErrors = false,
    this.saveFailedId = 0,
  });

  final ProfileFormStatus status;
  final List<DayForm> initial;

  /// Siete días, el 0 es el lunes.
  final List<DayForm> days;
  final bool showErrors;
  final int saveFailedId;

  bool get isSaving => status == ProfileFormStatus.saving;

  bool get isDirty {
    if (days.length != initial.length) return false;
    for (var i = 0; i < days.length; i++) {
      if (days[i] != initial[i]) return true;
    }
    return false;
  }

  /// «Si dejas un día en blanco, asumimos que puedes entrenar todo el día.»
  bool get hasBlankDays => days.any((d) => d.isBlank);

  ProfileError? hoursError(int day) =>
      showErrors ? ProfileValidators.dayHours(days[day].hours) : null;

  bool get isValid =>
      days.every((d) => ProfileValidators.dayHours(d.hours) == null);

  AvailabilityState copyWith({
    ProfileFormStatus? status,
    List<DayForm>? initial,
    List<DayForm>? days,
    bool? showErrors,
    int? saveFailedId,
  }) => AvailabilityState(
    status: status ?? this.status,
    initial: initial ?? this.initial,
    days: days ?? this.days,
    showErrors: showErrors ?? this.showErrors,
    saveFailedId: saveFailedId ?? this.saveFailedId,
  );
}
