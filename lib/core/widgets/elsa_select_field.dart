import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';
import 'elsa_sheet.dart';
import 'elsa_text_field.dart';

/// Campo de selección: se ve como `Campo de texto` (label en mayúsculas,
/// caja de 48 y error debajo) con CaretDown, y al tocarlo abre una
/// `Hoja inferior` con las opciones (la elegida lleva Check).
///
/// Propuesto: en Penpot los campos «País» o «Tipo de documento» se dibujan
/// como campos de texto con su valor; la hoja de opciones no está.
class ElsaSelectField<T> extends StatelessWidget {
  const ElsaSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.placeholder,
    this.errorText,
  });

  final String label;

  /// Valor → texto visible, en orden.
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T>? onChanged;
  final String? placeholder;
  final String? errorText;

  Future<void> _open(BuildContext context) async {
    final picked = await showElsaSheet<T>(
      context: context,
      builder: (sheet) => ElsaSheet(
        title: label,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final e in options.entries)
                    _Option(
                      label: e.value,
                      selected: e.key == selected,
                      onTap: () => Navigator.of(sheet).pop(e.key),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final value = selected == null ? null : options[selected];
    final hasError = errorText != null;
    return Opacity(
      opacity: onChanged == null ? ElsaOpacity.disabled : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: ElsaFieldLabel(label, error: hasError)),
          const SizedBox(height: ElsaSpace.space2),
          ElsaPressable(
            onTap: onChanged == null ? null : () => _open(context),
            dimWhenDisabled: false,
            semanticLabel: '$label: ${value ?? placeholder ?? ''}',
            builder: (context, states) => InputDecorator(
              isFocused: states.contains(WidgetState.focused),
              isHovering: states.contains(WidgetState.hovered),
              decoration: InputDecoration(
                errorText: errorText,
                errorMaxLines: 3,
                constraints: const BoxConstraints(
                  minHeight: ElsaSize.controlLg,
                ),
                suffixIcon: Icon(
                  ElsaIcons.caretDown,
                  size: ElsaSize.iconSm,
                  color: c.textSecondary,
                ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: ElsaSize.touch,
                  minHeight: ElsaSize.iconLg,
                ),
              ),
              child: Text(
                value ?? placeholder ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodySm.copyWith(
                  color: value == null ? c.textSecondary : c.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      builder: (context, states) => Container(
        constraints: const BoxConstraints(minHeight: ElsaSize.controlLg),
        padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space3),
        decoration: BoxDecoration(
          color: selected || states.contains(WidgetState.hovered)
              ? c.bgSelected
              : null,
          borderRadius: ElsaRadius.mdAll,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: t.bodySm.copyWith(
                  color: selected ? c.textBrand : c.textPrimary,
                ),
              ),
            ),
            if (selected)
              Icon(ElsaIcons.check, size: ElsaSize.iconSm, color: c.textBrand),
          ],
        ),
      ),
    );
  }
}
