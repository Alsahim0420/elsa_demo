import 'package:app_elsa_360/features/goals/domain/entities/own_race.dart';
import 'package:app_elsa_360/features/goals/domain/validators/goal_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 10, 9);

  test('nombre obligatorio', () {
    expect(GoalValidators.text('  '), GoalError.required);
    expect(GoalValidators.text('Maratón'), isNull);
  });

  test('la fecha de la carrera no puede haber pasado (hoy sí vale)', () {
    expect(GoalValidators.raceDate(null, today: today), GoalError.required);
    expect(
      GoalValidators.raceDate(DateTime(2026, 12, 9), today: today),
      GoalError.datePast,
    );
    expect(
      GoalValidators.raceDate(DateTime(2026, 12, 10), today: today),
      isNull,
    );
    expect(GoalValidators.raceDate(DateTime(2027, 9, 6), today: today), isNull);
  });

  test('distancia con coma o punto, entre 1 y 1.000 km', () {
    expect(GoalValidators.distance(''), GoalError.required);
    expect(GoalValidators.distance('abc'), GoalError.distanceRange);
    expect(GoalValidators.distance('0,5'), GoalError.distanceRange);
    expect(GoalValidators.distance('1001'), GoalError.distanceRange);
    expect(GoalValidators.distance('42,2'), isNull);
    expect(GoalValidators.parseDistance('42.2'), 42.2);
    expect(GoalValidators.formatDistance(42.2), '42,2');
    expect(GoalValidators.formatDistance(120), '120');
  });

  test('desnivel con punto de miles, entre 0 y 10.000 m', () {
    expect(GoalValidators.elevation(''), GoalError.required);
    expect(GoalValidators.elevation('20.000'), GoalError.elevationRange);
    expect(GoalValidators.elevation('2.100'), isNull);
    expect(GoalValidators.parseElevation('2.100'), 2100);
  });

  test('hora de largada HH:MM en 24 h', () {
    expect(GoalValidators.startTime(''), GoalError.required);
    expect(GoalValidators.startTime('6'), GoalError.timeInvalid);
    expect(GoalValidators.startTime('24:00'), GoalError.timeInvalid);
    expect(GoalValidators.startTime('06:60'), GoalError.timeInvalid);
    expect(GoalValidators.startTime('06:00'), isNull);
    expect(GoalValidators.parseTime('6:05'), const RaceStartTime(6, 5));
  });

  test('peso entre 30 y 250 kg', () {
    expect(GoalValidators.weight(null), GoalError.required);
    expect(GoalValidators.weight(20), GoalError.weightRange);
    expect(GoalValidators.weight(68), isNull);
  });

  test('nuevo día de la sesión obligatorio', () {
    expect(GoalValidators.day(null), GoalError.dayRequired);
    expect(GoalValidators.day(today), isNull);
  });

  test('normaliza tildes, mayúsculas y espacios', () {
    expect(
      GoalValidators.normalize('  Maratón   de MEDELLÍN '),
      'maraton de medellin',
    );
  });
}
