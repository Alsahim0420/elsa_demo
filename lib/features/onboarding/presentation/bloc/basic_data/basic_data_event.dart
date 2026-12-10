part of 'basic_data_bloc.dart';

sealed class BasicDataEvent {
  const BasicDataEvent();
}

final class BasicDataBirthDateChanged extends BasicDataEvent {
  const BasicDataBirthDateChanged(this.text);
  final String text;
}

final class BasicDataSexChanged extends BasicDataEvent {
  const BasicDataSexChanged(this.sex);
  final Sex sex;
}

final class BasicDataWeightChanged extends BasicDataEvent {
  const BasicDataWeightChanged(this.text);
  final String text;
}

final class BasicDataHeightChanged extends BasicDataEvent {
  const BasicDataHeightChanged(this.text);
  final String text;
}

final class BasicDataLevelChanged extends BasicDataEvent {
  const BasicDataLevelChanged(this.level);
  final SportLevel level;
}

/// «Guardar y continuar».
final class BasicDataSubmitted extends BasicDataEvent {
  const BasicDataSubmitted();
}
