import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// `Componentes / Progreso / ProgressBar`.
///
/// Cabecera (label 12/400 + porcentaje 12/400 `text.secondary`), separación 6,
/// pista de 6 `bg.surface-third` radio full con avance verde. El avance se
/// dibuja en 600 ms (sin animación si se reduce movimiento).
class ElsaProgressBar extends StatelessWidget {
  const ElsaProgressBar({
    super.key,
    required this.value,
    this.label,
    this.valueLabel,
    this.muted = false,
  });

  /// De 0 a 1.
  final double value;
  final String? label;

  /// Por defecto, «78 %».
  final String? valueLabel;

  /// Barra gris sin el valor a la vista («Tiempo transcurrido», RET-010).
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final v = value.clamp(0.0, 1.0);
    final percent = valueLabel ?? '${(v * 100).round()} %';
    final reduce = ElsaMotion.reduce(context);

    return Semantics(
      label: label,
      value: percent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Text(label!, style: t.label)),
                  if (!muted) ...[
                    const SizedBox(width: ElsaSpace.space2),
                    Flexible(
                      child: Text(
                        percent,
                        textAlign: TextAlign.end,
                        style: t.label.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          if (label != null) const SizedBox(height: ElsaSpace.space1_5),
          ClipRRect(
            borderRadius: ElsaRadius.fullAll,
            child: SizedBox(
              height: 6,
              child: ColoredBox(
                color: c.bgSurfaceThird,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduce ? v : 0, end: v),
                  duration: reduce ? Duration.zero : ElsaMotion.chart,
                  curve: ElsaMotion.standard,
                  builder: (context, animated, _) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: animated,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: muted ? c.textSecondary : c.bgBrand,
                        borderRadius: ElsaRadius.fullAll,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `Componentes / Progreso / PageIndicator`.
///
/// Activo 31 × 6 verde; inactivo 10 × 6 `text.primary`; separación 6.
/// El dot activo crece de 10 a 31 en 250 ms. Con [onSelected] cada dot se
/// puede tocar (área de 44 de alto) para ir a esa página.
class ElsaPageIndicator extends StatelessWidget {
  const ElsaPageIndicator({
    super.key,
    required this.count,
    required this.index,
    this.onSelected,
  });

  final int count;
  final int index;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.normal);
    Widget dot(int i) => AnimatedContainer(
      duration: duration,
      curve: ElsaMotion.standard,
      width: i == index ? 31 : 10,
      height: 6,
      decoration: BoxDecoration(
        color: i == index ? c.bgBrand : c.textPrimary,
        borderRadius: ElsaRadius.fullAll,
      ),
    );
    final select = onSelected;
    return Semantics(
      label: 'Página ${index + 1} de $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            if (select == null) ...[
              if (i > 0) const SizedBox(width: ElsaSpace.space1_5),
              dot(i),
            ] else
              ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => select(i),
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: i > 0 ? ElsaSpace.space1_5 : 0,
                      top: (ElsaSize.touch - 6) / 2,
                      bottom: (ElsaSize.touch - 6) / 2,
                    ),
                    child: dot(i),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// `Componentes / Progreso / Divider` (separador con texto).
///
/// Líneas de 1 px `border.default` a ambos lados de un texto 12/400,
/// separación 16. Sin [label] es una línea simple.
class ElsaDivider extends StatelessWidget {
  const ElsaDivider({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final line = Expanded(
      child: Container(
        height: ElsaBorderWidth.defaultWidth,
        color: c.borderDefault,
      ),
    );
    if (label == null) return Row(children: [line]);
    return SizedBox(
      height: 16,
      child: Row(
        children: [
          line,
          const SizedBox(width: ElsaSpace.space4),
          Text(label!, style: context.elsaText.label),
          const SizedBox(width: ElsaSpace.space4),
          line,
        ],
      ),
    );
  }
}

/// Paso de [ElsaStepper].
class ElsaStep {
  const ElsaStep({required this.title, this.description, this.done = false});

  final String title;
  final String? description;
  final bool done;
}

/// `Componentes / Progreso / Stepper`.
///
/// Pasos separados 32, línea vertical de 2 px `stepper.line` a 15 px del
/// borde. Paso de 32: completado verde con «✓», pendiente `bg.surface-third`.
/// Título 14/700 y descripción 14/400 (separación 4), a 16 del círculo.
class ElsaStepper extends StatelessWidget {
  const ElsaStepper({super.key, required this.steps});

  final List<ElsaStep> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Stack(
      children: [
        Positioned(
          left: 15,
          top: ElsaSize.controlSm / 2,
          bottom: ElsaSize.controlSm / 2,
          child: Container(
            width: ElsaBorderWidth.stepper,
            color: c.stepperLine,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(height: ElsaSpace.space8),
              Semantics(
                label:
                    'Paso ${i + 1}: ${steps[i].title}'
                    '${steps[i].done ? ', completado' : ', pendiente'}',
                child: ExcludeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: ElsaSize.controlSm,
                        height: ElsaSize.controlSm,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: steps[i].done ? c.bgBrand : c.bgSurfaceThird,
                          shape: BoxShape.circle,
                        ),
                        child: steps[i].done
                            ? Text(
                                '✓',
                                style: t.bodySm.copyWith(color: c.textOnBrand),
                              )
                            : null,
                      ),
                      const SizedBox(width: ElsaSpace.space4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              steps[i].title,
                              style: t.bodySm.copyWith(
                                fontWeight: ElsaFontWeight.bold,
                              ),
                            ),
                            if (steps[i].description != null) ...[
                              const SizedBox(height: ElsaSpace.space1),
                              Text(steps[i].description!, style: t.bodySm),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// `Componentes / Progreso / Stepper · instrucciones numeradas`.
///
/// Pasos separados 32. Círculo de 32 `bg.surface-third` con el número
/// 14/600 y texto 14/700 a 16, centrado en vertical.
class ElsaNumberedSteps extends StatelessWidget {
  const ElsaNumberedSteps({super.key, required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(height: ElsaSpace.space8),
          Row(
            children: [
              Container(
                width: ElsaSize.controlSm,
                height: ElsaSize.controlSm,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.bgSurfaceThird,
                  shape: BoxShape.circle,
                ),
                child: Text('${i + 1}', style: t.bodySmSemibold),
              ),
              const SizedBox(width: ElsaSpace.space4),
              Expanded(
                child: Text(
                  steps[i],
                  style: t.bodySm.copyWith(fontWeight: ElsaFontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Elemento de [ElsaBenefitList].
class ElsaBenefit {
  const ElsaBenefit({
    required this.title,
    this.description,
    this.included = true,
  });

  final String title;
  final String? description;

  /// `true` → Check; `false` → X.
  final bool included;
}

/// `Componentes / Progreso / BenefitList`.
///
/// Elementos separados 20. Icono 24 (Check o X) `text.primary`, a 10 del
/// texto: título 16/500 y descripción 14/400 (separación 4).
class ElsaBenefitList extends StatelessWidget {
  const ElsaBenefitList({super.key, required this.items});

  final List<ElsaBenefit> items;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: ElsaSpace.space5),
          Semantics(
            label:
                '${items[i].included ? 'Incluye' : 'No incluye'}: ${items[i].title}',
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    items[i].included ? ElsaIcons.check : ElsaIcons.x,
                    size: ElsaSize.iconLg,
                    color: c.textPrimary,
                  ),
                  const SizedBox(width: ElsaSpace.space2_5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].title,
                          style: t.bodyMd.copyWith(
                            fontWeight: ElsaFontWeight.medium,
                          ),
                        ),
                        if (items[i].description != null) ...[
                          const SizedBox(height: ElsaSpace.space1),
                          Text(items[i].description!, style: t.bodySm),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// `Componentes / Progreso / Card de plan` (sin seleccionar, seleccionada).
///
/// Borde 1 y radio 10. Cabecera de 26 (padding 4 × 12) con nombre 12/600;
/// cuerpo (padding 8 × 12, separación 4) con precio 18/700 Archivo y detalle
/// 12/400. Sin seleccionar: borde `border.default`, cabecera `bg.surface`,
/// textos secundarios. Seleccionada: fondo `bg.selected`, borde y textos
/// verdes, cabecera verde con texto `text.on-brand`.
class ElsaPlanCard extends StatelessWidget {
  const ElsaPlanCard({
    super.key,
    required this.name,
    required this.price,
    required this.detail,
    required this.selected,
    required this.onTap,
    this.centered = false,
  });

  final String name;
  final String price;
  final String detail;
  final bool selected;
  final VoidCallback? onTap;

  /// Contenido centrado (así va dentro del [ElsaPlanSelector]).
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.fast);
    final align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return ElsaPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: '$name, $price, $detail',
      builder: (context, _) => AnimatedContainer(
        duration: duration,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: selected ? c.bgSelected : null,
          borderRadius: ElsaRadius.mdAll,
          border: Border.all(
            color: selected ? c.borderBrand : c.borderDefault,
            width: ElsaBorderWidth.defaultWidth,
          ),
        ),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: duration,
                height: 26,
                padding: const EdgeInsets.symmetric(
                  horizontal: ElsaSpace.space3,
                ),
                alignment: Alignment.center,
                color: selected ? c.bgBrand : c.bgSurface,
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelSemibold.copyWith(
                    color: selected ? c.textOnBrand : c.textSecondary,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: centered ? 0 : ElsaSpace.space3,
                  vertical: ElsaSpace.space2,
                ),
                child: Column(
                  crossAxisAlignment: align,
                  children: [
                    Text(
                      price,
                      textAlign: textAlign,
                      style: t.titleSection.copyWith(
                        color: selected ? c.textBrand : c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: ElsaSpace.space1),
                    Text(
                      detail,
                      textAlign: textAlign,
                      style: t.label.copyWith(
                        color: selected ? c.textBrand : c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opción de [ElsaPlanSelector].
class ElsaPlanOption {
  const ElsaPlanOption({
    required this.name,
    required this.price,
    required this.detail,
  });

  final String name;
  final String price;
  final String detail;
}

/// `Componentes / Progreso / PlanSelector` (ELSA Pro).
/// Tres [ElsaPlanCard] en fila (flex 1, separación 8), contenido centrado.
class ElsaPlanSelector extends StatelessWidget {
  const ElsaPlanSelector({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ElsaPlanOption> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Planes',
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: ElsaSpace.space2),
              Expanded(
                child: ElsaPlanCard(
                  name: options[i].name,
                  price: options[i].price,
                  detail: options[i].detail,
                  selected: i == selectedIndex,
                  centered: true,
                  onTap: () => onSelected(i),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
