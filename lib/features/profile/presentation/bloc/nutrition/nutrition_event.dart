part of 'nutrition_bloc.dart';

sealed class NutritionEvent {
  const NutritionEvent();
}

final class NutritionStarted extends NutritionEvent {
  const NutritionStarted();
}

final class NutritionEdited extends NutritionEvent {
  const NutritionEdited(this.form);
  final NutritionForm form;
}

/// «Guardar cambios».
final class NutritionSubmitted extends NutritionEvent {
  const NutritionSubmitted();
}
