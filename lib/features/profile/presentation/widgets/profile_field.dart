import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

/// `ElsaTextField` cuyo texto viene del estado del bloc: guarda su propio
/// controlador y solo lo cambia si el estado trae otro texto (al cargar o
/// al recalcular), así el cursor no salta mientras se escribe.
class ProfileField extends StatefulWidget {
  const ProfileField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.placeholder,
    this.keyboardType,
    this.inputFormatters,
    this.enabled = true,
    this.textInputAction = TextInputAction.next,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final String? placeholder;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final TextInputAction textInputAction;

  /// Números con coma o punto (pesos, horas).
  static const decimal = TextInputType.numberWithOptions(decimal: true);
  static final decimalFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  ];
  static final integerFormatters = [FilteringTextInputFormatter.digitsOnly];

  @override
  State<ProfileField> createState() => _ProfileFieldState();
}

class _ProfileFieldState extends State<ProfileField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(ProfileField old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ElsaTextField(
    label: widget.label,
    controller: _controller,
    errorText: widget.errorText,
    placeholder: widget.placeholder,
    keyboardType: widget.keyboardType,
    inputFormatters: widget.inputFormatters,
    enabled: widget.enabled,
    textInputAction: widget.textInputAction,
    onChanged: widget.onChanged,
  );
}

/// `ElsaDateField` (DD/MM/AAAA con calendario) con el mismo manejo de
/// controlador que [ProfileField].
class ProfileDateField extends StatefulWidget {
  const ProfileDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.calendarLabel,
    this.errorText,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String calendarLabel;
  final String? errorText;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  State<ProfileDateField> createState() => _ProfileDateFieldState();
}

class _ProfileDateFieldState extends State<ProfileDateField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(ProfileDateField old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.text) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ElsaDateField(
    label: widget.label,
    controller: _controller,
    onChanged: widget.onChanged,
    errorText: widget.errorText,
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    calendarLabel: widget.calendarLabel,
  );
}
