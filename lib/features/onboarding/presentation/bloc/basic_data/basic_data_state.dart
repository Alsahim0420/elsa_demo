part of 'basic_data_bloc.dart';

enum BasicDataStatus { editing, saving, saved, failure }

final class BasicDataState {
  const BasicDataState({
    required this.fields,
    required this.today,
    this.birthDate = '',
    this.sex,
    this.weight = '',
    this.height = '',
    this.level,
    this.showErrors = false,
    this.status = BasicDataStatus.editing,
    this.failure,
  });

  /// Pide lo que falta; si no falta nada, deja editar todo.
  factory BasicDataState.from(BasicProfile p, {required DateTime today}) {
    final missing = p.missing;
    return BasicDataState(
      fields: missing.isEmpty ? BasicField.values.toSet() : missing,
      today: today,
      birthDate: p.birthDate == null ? '' : _formatDate(p.birthDate!),
      sex: p.sex,
      weight: p.weightKg == null ? '' : _formatNumber(p.weightKg!),
      height: p.heightCm?.toString() ?? '',
      level: p.level,
    );
  }

  static String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String _formatNumber(double v) => v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toString().replaceAll('.', ',');

  /// Campos que se muestran.
  final Set<BasicField> fields;

  /// Fecha de hoy, para la edad mínima.
  final DateTime today;
  final String birthDate;
  final Sex? sex;
  final String weight;
  final String height;
  final SportLevel? level;
  final bool showErrors;
  final BasicDataStatus status;
  final Failure? failure;

  bool shows(BasicField f) => fields.contains(f);

  OnboardingError? _error(BasicField f) => switch (f) {
    BasicField.birthDate => OnboardingValidators.birthDate(
      birthDate,
      now: today,
    ),
    BasicField.sex => OnboardingValidators.choice(sex),
    BasicField.weight => OnboardingValidators.weight(weight),
    BasicField.height => OnboardingValidators.height(height),
    BasicField.level => OnboardingValidators.choice(level),
  };

  /// Error visible de [f] (solo tras el primer intento).
  OnboardingError? errorOf(BasicField f) =>
      showErrors && shows(f) ? _error(f) : null;

  bool get isValid => fields.every((f) => _error(f) == null);

  bool get isSaving => status == BasicDataStatus.saving;

  /// Solo los campos pedidos (el caso de uso los combina con los demás).
  BasicProfile toProfile() => BasicProfile(
    birthDate: shows(BasicField.birthDate)
        ? OnboardingValidators.parseDate(birthDate)
        : null,
    sex: shows(BasicField.sex) ? sex : null,
    weightKg: shows(BasicField.weight)
        ? OnboardingValidators.parseWeight(weight)
        : null,
    heightCm: shows(BasicField.height)
        ? OnboardingValidators.parseHeight(height)
        : null,
    level: shows(BasicField.level) ? level : null,
  );

  BasicDataState copyWith({
    String? birthDate,
    Sex? sex,
    String? weight,
    String? height,
    SportLevel? level,
    bool? showErrors,
    BasicDataStatus? status,
    Failure? Function()? failure,
  }) => BasicDataState(
    fields: fields,
    today: today,
    birthDate: birthDate ?? this.birthDate,
    sex: sex ?? this.sex,
    weight: weight ?? this.weight,
    height: height ?? this.height,
    level: level ?? this.level,
    showErrors: showErrors ?? this.showErrors,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
  );
}
