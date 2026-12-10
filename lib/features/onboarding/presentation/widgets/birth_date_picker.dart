import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/validators/onboarding_validators.dart';

/// «Fecha de nacimiento» con ruedas (día · mes · año) y la edad debajo,
/// como en la puerta de datos básicos y en el paso 2 del asistente.
///
/// Solo deja elegir fechas con la edad mínima cumplida, hasta 100 años
/// atrás. El valor se entrega como texto DD/MM/AAAA, igual que antes con el
/// campo, para no cambiar los validadores.
class BirthDatePicker extends StatelessWidget {
  const BirthDatePicker({
    super.key,
    required this.value,
    required this.today,
    required this.onChanged,
    this.label,
    this.errorText,
  });

  /// Texto actual (DD/MM/AAAA); vacío si aún no se eligió.
  final String value;

  /// Fecha de hoy, para la edad.
  final DateTime today;
  final ValueChanged<String> onChanged;
  final String? label;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final day = DateUtils.dateOnly(today);
    return ElsaWheelDatePicker(
      label: label,
      value: OnboardingValidators.parseDate(value),
      firstDate: DateTime(day.year - 100, day.month, day.day),
      lastDate: DateTime(
        day.year - OnboardingValidators.minAge,
        day.month,
        day.day,
      ),
      initialDate: DateTime(day.year - 30),
      monthLabels: s.monthLabelsShort,
      describe: s.longDate,
      caption: (d) => s.yearsOld(OnboardingValidators.ageOn(d, day)),
      hint: s.dateHint,
      errorText: errorText,
      dayLabel: s.dayLabel,
      monthLabel: s.monthLabel,
      yearLabel: s.yearLabel,
      onChanged: (d) => onChanged(ElsaDateField.format(d)),
    );
  }
}
