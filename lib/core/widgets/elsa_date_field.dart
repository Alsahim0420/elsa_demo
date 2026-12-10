import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_text_field.dart';

/// `Campo · Fecha` (Penpot · 02 Onboarding, «Fecha de nacimiento»).
///
/// Un [ElsaTextField] con máscara DD/MM/AAAA (las barras se ponen solas) y
/// CalendarDots 16 `text.secondary` a la derecha, que abre el calendario
/// del sistema. Devuelve siempre el texto: validarlo es tarea del dominio.
class ElsaDateField extends StatelessWidget {
  const ElsaDateField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.placeholder = 'DD/MM/AAAA',
    this.errorText,
    this.firstDate,
    this.lastDate,
    this.calendarLabel = 'Abrir calendario',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? label;
  final String? semanticLabel;
  final String placeholder;
  final String? errorText;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String calendarLabel;

  static String format(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final last = lastDate ?? now;
    final first = firstDate ?? DateTime(now.year - 100);
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDate: last,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null) return;
    final text = format(picked);
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    onChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return ElsaTextField(
      label: label,
      semanticLabel: semanticLabel,
      placeholder: placeholder,
      controller: controller,
      errorText: errorText,
      keyboardType: TextInputType.number,
      inputFormatters: const [DateMaskFormatter()],
      onChanged: onChanged,
      trailing: IconButton(
        onPressed: () => _pick(context),
        tooltip: calendarLabel,
        icon: Icon(
          ElsaIcons.calendarDots,
          size: ElsaSize.iconSm,
          color: c.textSecondary,
        ),
      ),
    );
  }
}

/// Deja solo dígitos (máx. 8) y escribe DD/MM/AAAA.
class DateMaskFormatter extends TextInputFormatter {
  const DateMaskFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 8) digits = digits.substring(0, 8);
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) out.write('/');
      out.write(digits[i]);
    }
    final text = out.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
