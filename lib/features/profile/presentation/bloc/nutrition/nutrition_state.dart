part of 'nutrition_bloc.dart';

/// Lo que se escribe en Nutrición (pesos con coma o punto).
final class NutritionForm {
  const NutritionForm({
    this.weight = '',
    this.targetWeight = '',
    this.height = '',
    this.bodyType,
    this.diet,
  });

  factory NutritionForm.of(BodyMetrics b) => NutritionForm(
    weight: b.weightKg == null ? '' : decimal(b.weightKg!),
    targetWeight: b.targetWeightKg == null ? '' : decimal(b.targetWeightKg!),
    height: b.heightCm?.toString() ?? '',
    bodyType: b.bodyType,
    diet: b.diet,
  );

  final String weight;
  final String targetWeight;
  final String height;
  final BodyType? bodyType;
  final Diet? diet;

  /// 68.5 → «68,5»; 65.0 → «65».
  static String decimal(double v) => v == v.roundToDouble()
      ? v.round().toString()
      : v.toStringAsFixed(1).replaceAll('.', ',');

  double? get weightKg => Units.parseDecimal(weight);
  double? get targetWeightKg => Units.parseDecimal(targetWeight);

  /// «Te faltan 3,5 kg por bajar» (en vivo mientras se escribe).
  double? get toTarget {
    final w = weightKg, t = targetWeightKg;
    if (w == null || t == null) return null;
    return w - t;
  }

  BodyMetrics toEntity() => BodyMetrics(
    weightKg: weightKg,
    targetWeightKg: targetWeightKg,
    heightCm: int.tryParse(height.trim()),
    bodyType: bodyType,
    diet: diet,
  );

  NutritionForm copyWith({
    String? weight,
    String? targetWeight,
    String? height,
    BodyType? bodyType,
    Diet? diet,
  }) => NutritionForm(
    weight: weight ?? this.weight,
    targetWeight: targetWeight ?? this.targetWeight,
    height: height ?? this.height,
    bodyType: bodyType ?? this.bodyType,
    diet: diet ?? this.diet,
  );

  @override
  bool operator ==(Object other) =>
      other is NutritionForm &&
      other.weight == weight &&
      other.targetWeight == targetWeight &&
      other.height == height &&
      other.bodyType == bodyType &&
      other.diet == diet;

  @override
  int get hashCode => Object.hash(weight, targetWeight, height, bodyType, diet);
}

final class NutritionState {
  const NutritionState({
    this.status = ProfileFormStatus.loading,
    this.initial = const NutritionForm(),
    this.form = const NutritionForm(),
    this.showErrors = false,
    this.saveFailedId = 0,
    this.outcome = ProfileSaveOutcome.saved,
  });

  final ProfileFormStatus status;
  final NutritionForm initial;
  final NutritionForm form;
  final bool showErrors;
  final int saveFailedId;
  final ProfileSaveOutcome outcome;

  bool get isSaving => status == ProfileFormStatus.saving;
  bool get isDirty => form != initial;

  ProfileError? get weightError =>
      showErrors ? ProfileValidators.weight(form.weight) : null;
  ProfileError? get targetWeightError => showErrors
      ? ProfileValidators.weight(form.targetWeight, optional: true)
      : null;
  ProfileError? get heightError =>
      showErrors ? ProfileValidators.height(form.height) : null;

  bool get isValid =>
      ProfileValidators.weight(form.weight) == null &&
      ProfileValidators.weight(form.targetWeight, optional: true) == null &&
      ProfileValidators.height(form.height) == null;

  NutritionState copyWith({
    ProfileFormStatus? status,
    NutritionForm? initial,
    NutritionForm? form,
    bool? showErrors,
    int? saveFailedId,
    ProfileSaveOutcome? outcome,
  }) => NutritionState(
    status: status ?? this.status,
    initial: initial ?? this.initial,
    form: form ?? this.form,
    showErrors: showErrors ?? this.showErrors,
    saveFailedId: saveFailedId ?? this.saveFailedId,
    outcome: outcome ?? this.outcome,
  );
}
