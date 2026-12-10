import '../entities/training.dart';

/// Orden de los pasos del asistente, saltando los de [skipped] (p. ej.
/// «Cuéntanos de ti» si esos datos ya estaban completos al abrirlo).
abstract final class WizardFlow {
  /// Pasos que se ven, en orden.
  static List<WizardStep> visible(Set<WizardStep> skipped) => [
    for (final s in WizardStep.values)
      if (!skipped.contains(s)) s,
  ];

  /// Siguiente paso visible, o `null` en el último.
  static WizardStep? next(WizardStep step, Set<WizardStep> skipped) {
    final steps = visible(skipped);
    final i = steps.indexOf(step);
    return i >= 0 && i < steps.length - 1 ? steps[i + 1] : null;
  }

  /// Paso visible anterior, o `null` en el primero.
  static WizardStep? previous(WizardStep step, Set<WizardStep> skipped) {
    final steps = visible(skipped);
    final i = steps.indexOf(step);
    return i > 0 ? steps[i - 1] : null;
  }

  /// Solo se puede saltar «Cuéntanos de ti» y solo si los datos ya están.
  static Set<WizardStep> skippable({required bool hasTrainingData}) =>
      hasTrainingData ? {WizardStep.aboutYou} : const {};
}
