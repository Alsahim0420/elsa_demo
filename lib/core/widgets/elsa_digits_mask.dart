import 'package:flutter/services.dart';

/// Escribe solo dígitos y pone los separadores de [mask], donde `#` es un
/// dígito: `##/##/####, ##:##` o `##/##/#### a ##/##/####`.
class ElsaDigitsMask extends TextInputFormatter {
  const ElsaDigitsMask(this.mask);

  /// «DD/MM/AAAA, HH:MM» (CLUB-030).
  static const moment = ElsaDigitsMask('##/##/####, ##:##');

  /// «DD/MM/AAAA a DD/MM/AAAA» (CLUB-031).
  static const dateRange = ElsaDigitsMask('##/##/#### a ##/##/####');

  final String mask;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final out = StringBuffer();
    var i = 0;
    for (var m = 0; m < mask.length && i < digits.length; m++) {
      out.write(mask[m] == '#' ? digits[i++] : mask[m]);
    }
    final text = out.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
