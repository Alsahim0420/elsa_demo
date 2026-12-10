import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/training.dart';
import 'package:app_elsa_360/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:app_elsa_360/features/onboarding/domain/validators/wizard_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 9);

  group('fecha de nacimiento', () {
    test('lee DD/MM/AAAA y rechaza fechas que no existen', () {
      expect(
        OnboardingValidators.parseDate('14/03/1990'),
        DateTime(1990, 3, 14),
      );
      expect(OnboardingValidators.parseDate('31/02/1990'), isNull);
      expect(OnboardingValidators.parseDate('1990-03-14'), isNull);
      expect(OnboardingValidators.parseDate('14/3/1990'), isNull);
    });

    test('obligatoria, válida y con al menos 16 años', () {
      String? v(String t) => OnboardingValidators.birthDate(t, now: now)?.name;
      expect(v(''), 'required');
      expect(v('31/02/1990'), 'dateInvalid');
      expect(v('01/01/2030'), 'dateInvalid');
      // Caso del diseño: «Debes tener al menos 16 años para usar ELSA.»
      expect(v('14/03/2012'), 'tooYoung');
      // Cumple 16 hoy: vale; mañana: todavía no.
      expect(v('09/12/2010'), isNull);
      expect(v('10/12/2010'), 'tooYoung');
      expect(v('14/03/1990'), isNull);
    });
  });

  test('peso con coma o punto, entre 30 y 250 kg', () {
    expect(OnboardingValidators.weight(''), OnboardingError.required);
    expect(OnboardingValidators.weight('68'), isNull);
    expect(OnboardingValidators.weight('68,5'), isNull);
    expect(OnboardingValidators.parseWeight('68,5'), 68.5);
    expect(OnboardingValidators.weight('20'), OnboardingError.weightRange);
    expect(OnboardingValidators.weight('300'), OnboardingError.weightRange);
  });

  test('estatura entera entre 120 y 230 cm', () {
    expect(OnboardingValidators.height(''), OnboardingError.required);
    expect(OnboardingValidators.height('172'), isNull);
    expect(OnboardingValidators.height('90'), OnboardingError.heightRange);
    expect(OnboardingValidators.height('17,5'), OnboardingError.heightRange);
  });

  test('objetivo y días del asistente', () {
    const empty = TrainingDraft();
    expect(OnboardingValidators.goal(empty), OnboardingError.goalRequired);
    expect(
      OnboardingValidators.goal(
        const TrainingDraft(intent: TrainingIntent.race),
      ),
      OnboardingError.goalRequired,
    );
    expect(
      OnboardingValidators.goal(
        const TrainingDraft(intent: TrainingIntent.race, goalId: 'x'),
      ),
      isNull,
    );
    expect(OnboardingValidators.days({}), OnboardingError.daysRequired);
    expect(OnboardingValidators.days({Weekday.monday}), isNull);
  });

  test('la puerta de datos solo pide lo que falta', () {
    final p = BasicProfile(birthDate: DateTime(1990), weightKg: 62);
    expect(p.missing, {BasicField.sex, BasicField.height, BasicField.level});
    expect(p.isComplete, isFalse);
    expect(p.hasTrainingData, isFalse);
  });

  group('orden del asistente', () {
    test('sin saltos: objetivo → datos → disponibilidad → resumen', () {
      expect(WizardFlow.next(WizardStep.goal, {}), WizardStep.aboutYou);
      expect(WizardFlow.next(WizardStep.summary, {}), isNull);
      expect(WizardFlow.previous(WizardStep.goal, {}), isNull);
      expect(
        WizardFlow.previous(WizardStep.availability, {}),
        WizardStep.aboutYou,
      );
    });

    test('«Cuéntanos de ti» se salta solo si los datos ya están', () {
      final skipped = WizardFlow.skippable(hasTrainingData: true);
      expect(skipped, {WizardStep.aboutYou});
      expect(WizardFlow.skippable(hasTrainingData: false), isEmpty);
      expect(
        WizardFlow.next(WizardStep.goal, skipped),
        WizardStep.availability,
      );
      expect(
        WizardFlow.previous(WizardStep.availability, skipped),
        WizardStep.goal,
      );
      expect(WizardFlow.visible(skipped), hasLength(3));
    });
  });
}
