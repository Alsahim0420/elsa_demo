import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_pressable.dart';

/// Pista del interruptor.
///
/// * [ElsaToggleSize.regular] · 44 × 24, pulgar 18 (`Campo / Switch`).
/// * [ElsaToggleSize.compact] · 40 × 24, pulgar 20, padding 2 (`Lista / DeviceRow`).
///
/// Activado: pista verde con pulgar `bg.canvas`. Desactivado: pista
/// `bg.surface-raised`, borde `border.input` y pulgar `text.primary`.
enum ElsaToggleSize { regular, compact }

class ElsaToggle extends StatelessWidget {
  const ElsaToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = ElsaToggleSize.regular,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final ElsaToggleSize size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return ElsaPressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      isButton: false,
      toggled: value,
      semanticLabel: semanticLabel,
      borderRadius: ElsaRadius.fullAll,
      builder: (context, _) => ElsaToggleTrack(value: value, size: size),
    );
  }
}

/// Solo el dibujo de la pista (sin interacción), para componer.
class ElsaToggleTrack extends StatelessWidget {
  const ElsaToggleTrack({
    super.key,
    required this.value,
    this.size = ElsaToggleSize.regular,
  });

  final bool value;
  final ElsaToggleSize size;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final compact = size == ElsaToggleSize.compact;
    final width = compact ? 40.0 : 44.0;
    const height = 24.0;
    final thumb = compact ? 20.0 : 18.0;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.fast);

    return AnimatedContainer(
      duration: duration,
      width: width,
      height: height,
      padding: EdgeInsets.all(
        compact ? ElsaSpace.space0_5 : (height - thumb) / 2,
      ),
      decoration: BoxDecoration(
        color: value ? c.bgBrand : c.bgSurfaceRaised,
        borderRadius: ElsaRadius.fullAll,
        border: compact && value
            ? null
            : Border.all(
                color: value ? c.borderBrand : c.borderInput,
                width: ElsaBorderWidth.defaultWidth,
              ),
      ),
      child: AnimatedAlign(
        duration: duration,
        curve: ElsaMotion.standard,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: thumb,
          height: thumb,
          decoration: BoxDecoration(
            color: value ? c.bgCanvas : c.textPrimary,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// `Componentes / Campo / Switch` (activado, desactivado).
///
/// Fila de 44: texto 16/400 a la izquierda; a la derecha el estado en
/// 12/400 `text.secondary` («Activado» / «Desactivado») y la pista,
/// separación 8. Toda la fila es pulsable.
class ElsaSwitch extends StatelessWidget {
  const ElsaSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onLabel = 'Activado',
    this.offLabel = 'Desactivado',
    this.showStateLabel = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String onLabel;
  final String offLabel;
  final bool showStateLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;

    return ElsaPressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      isButton: false,
      toggled: value,
      semanticLabel: label,
      builder: (context, _) => SizedBox(
        height: ElsaSize.touch,
        child: Row(
          children: [
            Expanded(
              child: ExcludeSemantics(child: Text(label, style: t.bodyMd)),
            ),
            const SizedBox(width: ElsaSpace.space3),
            if (showStateLabel) ...[
              ExcludeSemantics(
                child: Text(
                  value ? onLabel : offLabel,
                  style: t.label.copyWith(color: c.textSecondary),
                ),
              ),
              const SizedBox(width: ElsaSpace.space2),
            ],
            ElsaToggleTrack(value: value),
          ],
        ),
      ),
    );
  }
}
