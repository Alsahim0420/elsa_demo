import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/validators/goal_validators.dart';

/// «Fecha de la carrera» con ruedas (día · mes · año): de hoy a
/// [GoalValidators.maxYearsAhead] años, con los días que faltan debajo.
class RaceDatePicker extends StatelessWidget {
  const RaceDatePicker({
    super.key,
    required this.value,
    required this.today,
    required this.onChanged,
    this.errorText,
  });

  final DateTime? value;
  final DateTime today;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final day = DateUtils.dateOnly(today);
    return ElsaWheelDatePicker(
      label: s.raceDateLabel,
      value: value,
      firstDate: day,
      lastDate: DateTime(
        day.year + GoalValidators.maxYearsAhead,
        day.month,
        day.day,
      ),
      initialDate: value ?? day,
      monthLabels: s.monthLabelsShort,
      describe: s.shortDate,
      caption: (d) => '${s.goalDaysLeft} ${s.days(d.difference(day).inDays)}',
      hint: s.dateHint,
      errorText: errorText,
      dayLabel: s.dayLabel,
      monthLabel: s.monthLabel,
      yearLabel: s.yearLabel,
      onChanged: onChanged,
    );
  }
}
