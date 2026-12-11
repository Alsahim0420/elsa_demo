/// Sexo (en Penpot, «Prefiero no decir» está oculto).
enum Sex { male, female }

/// Nivel deportivo.
enum SportLevel { beginner, intermediate, advanced }

/// Datos de la puerta «Datos básicos».
enum BasicField { birthDate, sex, weight, height, level }

/// Datos con los que se calculan zonas, carga y plan. Son una vista del
/// perfil (`Profile`): fecha de nacimiento, sexo y nivel salen de los datos
/// personales; peso y estatura, de las medidas.
class BasicProfile {
  const BasicProfile({
    this.birthDate,
    this.sex,
    this.weightKg,
    this.heightCm,
    this.level,
  });

  final DateTime? birthDate;
  final Sex? sex;
  final double? weightKg;
  final int? heightCm;
  final SportLevel? level;

  /// Lo que falta: la puerta solo pide estos campos.
  Set<BasicField> get missing => {
    if (birthDate == null) BasicField.birthDate,
    if (sex == null) BasicField.sex,
    if (weightKg == null) BasicField.weight,
    if (heightCm == null) BasicField.height,
    if (level == null) BasicField.level,
  };

  bool get isComplete => missing.isEmpty;

  /// Lo que pide el paso 2 del asistente (nivel, peso, estatura y fecha).
  bool get hasTrainingData =>
      level != null &&
      weightKg != null &&
      heightCm != null &&
      birthDate != null;

  BasicProfile copyWith({
    DateTime? birthDate,
    Sex? sex,
    double? weightKg,
    int? heightCm,
    SportLevel? level,
  }) => BasicProfile(
    birthDate: birthDate ?? this.birthDate,
    sex: sex ?? this.sex,
    weightKg: weightKg ?? this.weightKg,
    heightCm: heightCm ?? this.heightCm,
    level: level ?? this.level,
  );
}
