/// Pasos del asistente «Preparar el entreno», en orden.
enum WizardStep { goal, aboutYou, availability, summary }

enum Sport { cycling, running }

/// Intención del paso 1.
enum TrainingIntent { race, iconicClimb, improveSkill, keepFit }

/// Días de la semana (lunes primero).
enum Weekday { monday, tuesday, wednesday, thursday, friday, saturday, sunday }

/// Calentamientos que ofrece el paso 3.
const warmUpOptions = [10, 15, 20];

/// Horas por día que se asumen mientras no exista el ajuste por día (en
/// Penpot dice «Luego ajusta las horas de cada día», sin diseño todavía).
const defaultHoursPerDay = 1.5;

/// Objetivo del catálogo.
class TrainingGoal {
  const TrainingGoal({
    required this.id,
    required this.name,
    required this.sport,
    required this.intent,
    this.description,
  });

  final String id;
  final String name;
  final Sport sport;
  final TrainingIntent intent;
  final String? description;
}

/// Respuestas del asistente. Se guarda como borrador en cada paso para
/// retomarlo donde quedó (aunque se cierre la app).
class TrainingDraft {
  const TrainingDraft({
    this.step = WizardStep.goal,
    this.sport = Sport.cycling,
    this.intent,
    this.goalId,
    this.goalName,
    this.days = const {},
    this.warmUpMinutes = 15,
  });

  final WizardStep step;
  final Sport sport;
  final TrainingIntent? intent;
  final String? goalId;

  /// Nombre del objetivo elegido, para el resumen.
  final String? goalName;
  final Set<Weekday> days;
  final int warmUpMinutes;

  double get weeklyHours => days.length * defaultHoursPerDay;

  TrainingDraft copyWith({
    WizardStep? step,
    Sport? sport,
    TrainingIntent? Function()? intent,
    String? Function()? goalId,
    String? Function()? goalName,
    Set<Weekday>? days,
    int? warmUpMinutes,
  }) => TrainingDraft(
    step: step ?? this.step,
    sport: sport ?? this.sport,
    intent: intent != null ? intent() : this.intent,
    goalId: goalId != null ? goalId() : this.goalId,
    goalName: goalName != null ? goalName() : this.goalName,
    days: days ?? this.days,
    warmUpMinutes: warmUpMinutes ?? this.warmUpMinutes,
  );
}

/// Plan creado al terminar el asistente (resumen).
class TrainingPlanSummary {
  const TrainingPlanSummary({
    required this.goalName,
    required this.daysPerWeek,
    required this.weeklyHours,
    required this.initialFtpWatts,
  });

  final String goalName;
  final int daysPerWeek;
  final double weeklyHours;
  final int initialFtpWatts;
}
