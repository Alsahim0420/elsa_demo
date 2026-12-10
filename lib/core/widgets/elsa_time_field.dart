import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'elsa_text_field.dart';

/// Campo de hora HH:MM (propuesto: en Penpot es un `TextField` con el
/// placeholder «HH:MM», sin máscara definida).
///
/// Un [ElsaTextField] numérico que pone los dos puntos solo. Devuelve
/// siempre el texto: validarlo es tarea del dominio.
class ElsaTimeField extends StatelessWidget {
  const ElsaTimeField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.placeholder = 'HH:MM',
    this.errorText,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? label;
  final String? semanticLabel;
  final String placeholder;
  final String? errorText;

  @override
  Widget build(BuildContext context) => ElsaTextField(
    label: label,
    semanticLabel: semanticLabel,
    placeholder: placeholder,
    controller: controller,
    errorText: errorText,
    keyboardType: TextInputType.number,
    inputFormatters: const [TimeMaskFormatter()],
    onChanged: onChanged,
  );
}

/// Deja solo dígitos (máximo 4) y pone «:» tras los dos primeros.
class TimeMaskFormatter extends TextInputFormatter {
  const TimeMaskFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 4) digits = digits.substring(0, 4);
    final text = digits.length > 2
        ? '${digits.substring(0, 2)}:${digits.substring(2)}'
        : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
