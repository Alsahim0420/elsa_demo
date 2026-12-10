import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_icons.dart';
import 'elsa_text_field.dart';

/// Selector numérico con regla deslizable (peso, estatura…). No viene de
/// Penpot: es una propuesta para no escribir números a mano.
///
/// Arriba, el valor en grande con su unidad entre «−» y «+»; abajo, una
/// regla que se arrastra y se ajusta a la marca más cercana, con una
/// vibración suave en cada paso. Mientras [value] es `null` se muestra
/// [initialValue] atenuado y [hint]: aún no se ha elegido nada.
///
/// Para lectores de pantalla es un control deslizante (subir y bajar).
class ElsaRulerPicker extends StatefulWidget {
  const ElsaRulerPicker({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.min,
    required this.max,
    required this.initialValue,
    required this.onChanged,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.step = 1,
    this.majorEvery = 10,
    this.decimals = 0,
    this.hint,
    this.errorText,
  });

  final String label;

  /// Unidad junto al valor («kg», «cm»).
  final String unit;

  /// Valor elegido, o `null` si aún no se ha elegido.
  final double? value;
  final double min;
  final double max;

  /// Dónde empieza la regla si no hay valor.
  final double initialValue;
  final ValueChanged<double> onChanged;

  /// Etiquetas de «−» y «+» para lectores de pantalla.
  final String decreaseLabel;
  final String increaseLabel;

  /// Lo que avanza cada marca.
  final double step;

  /// Cada cuántas marcas va una marca larga con su número.
  final int majorEvery;

  /// Decimales del valor mostrado (con coma).
  final int decimals;

  /// Texto bajo la regla mientras no hay valor.
  final String? hint;
  final String? errorText;

  @override
  State<ElsaRulerPicker> createState() => _ElsaRulerPickerState();
}

class _ElsaRulerPickerState extends State<ElsaRulerPicker> {
  /// Separación entre marcas.
  static const _spacing = ElsaSpace.space2_5;

  late final ScrollController _scroll;
  late int _index;

  /// La regla se mueve por código (botones o valor nuevo): no avisa.
  bool _moving = false;

  /// La persona está arrastrando la regla.
  bool _dragging = false;

  int get _count => ((widget.max - widget.min) / widget.step).round() + 1;

  int _indexOf(double v) =>
      ((v - widget.min) / widget.step).round().clamp(0, _count - 1);

  double _valueOf(int i) => widget.min + i * widget.step;

  String _format(double v) =>
      v.toStringAsFixed(widget.decimals).replaceAll('.', ',');

  String _unitText(int i) =>
      '${_format(_valueOf(i.clamp(0, _count - 1)))} ${widget.unit}';

  @override
  void initState() {
    super.initState();
    _index = _indexOf(widget.value ?? widget.initialValue);
    _scroll = ScrollController(initialScrollOffset: _index * _spacing)
      ..addListener(_onScroll);
  }

  @override
  void didUpdateWidget(ElsaRulerPicker old) {
    super.didUpdateWidget(old);
    final value = widget.value;
    if (value != null && !_dragging && _indexOf(value) != _index) {
      _moveTo(_indexOf(value));
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_moving) return;
    final i = (_scroll.offset / _spacing).round().clamp(0, _count - 1);
    if (i == _index) return;
    setState(() => _index = i);
    HapticFeedback.selectionClick();
    widget.onChanged(_valueOf(i));
  }

  Future<void> _moveTo(int i) async {
    setState(() => _index = i);
    if (!_scroll.hasClients) return;
    _moving = true;
    final target = i * _spacing;
    if (ElsaMotion.reduce(context)) {
      _scroll.jumpTo(target);
    } else {
      await _scroll.animateTo(
        target,
        duration: ElsaMotion.fast,
        curve: ElsaMotion.standard,
      );
    }
    _moving = false;
  }

  /// «−» o «+». Sin valor elegido, parte del inicial.
  void _stepBy(int delta) {
    final i = (_index + delta).clamp(0, _count - 1);
    if (i == _index && widget.value != null) return;
    HapticFeedback.selectionClick();
    widget.onChanged(_valueOf(i));
    _moveTo(i);
  }

  bool _onNotification(ScrollNotification n) {
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _dragging = true;
    } else if (n is ScrollEndNotification) {
      _dragging = false;
      // Se ajusta a la marca más cercana.
      final target = _index * _spacing;
      if (!_moving && (_scroll.offset - target).abs() > 0.5) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _moveTo(_index);
        });
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final chosen = widget.value != null;
    final shown = widget.value ?? _valueOf(_index);
    final error = widget.errorText;
    final valueText = '${_format(shown)} ${widget.unit}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaFieldLabel(widget.label, error: error != null),
        const SizedBox(height: ElsaSpace.space2),
        Semantics(
          slider: true,
          label: widget.label,
          value: valueText,
          hint: chosen ? null : widget.hint,
          increasedValue: _unitText(_index + 1),
          decreasedValue: _unitText(_index - 1),
          onIncrease: () => _stepBy(1),
          onDecrease: () => _stepBy(-1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSurface,
              borderRadius: ElsaRadius.lgAll,
              border: Border.all(
                color: error != null ? c.statusDangerFg : c.borderInput,
                width: ElsaBorderWidth.defaultWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space3),
              child: Column(
                children: [
                  ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ElsaSpace.space2,
                      ),
                      child: Row(
                        children: [
                          ElsaIconButton(
                            icon: ElsaIcons.minus,
                            semanticLabel: widget.decreaseLabel,
                            color: c.textSecondary,
                            onPressed: () => _stepBy(-1),
                          ),
                          Expanded(
                            child: AnimatedOpacity(
                              opacity: chosen ? 1 : ElsaOpacity.inactive,
                              duration: ElsaMotion.durationOf(
                                context,
                                ElsaMotion.fast,
                              ),
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: _format(shown),
                                      style: t.displayMd,
                                    ),
                                    TextSpan(
                                      text: ' ${widget.unit}',
                                      style: t.bodyMd.copyWith(
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          ElsaIconButton(
                            icon: ElsaIcons.plus,
                            semanticLabel: widget.increaseLabel,
                            color: c.textSecondary,
                            onPressed: () => _stepBy(1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: ElsaSpace.space2),
                  ExcludeSemantics(child: _ruler(context)),
                  if (!chosen && widget.hint != null) ...[
                    const SizedBox(height: ElsaSpace.space2),
                    ExcludeSemantics(
                      child: Text(
                        widget.hint!,
                        style: t.caption.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: ElsaSpace.space2),
          Text(error, style: t.bodySm.copyWith(color: c.statusDangerFg)),
        ],
      ],
    );
  }

  Widget _ruler(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    const height = ElsaSpace.space12 + ElsaSpace.space2;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final half = constraints.maxWidth / 2;
          return Stack(
            children: [
              ShaderMask(
                // Se desvanece hacia los bordes.
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => LinearGradient(
                  colors: [
                    c.textPrimary.withValues(alpha: 0),
                    c.textPrimary,
                    c.textPrimary,
                    c.textPrimary.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.25, 0.75, 1],
                ).createShader(rect),
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onNotification,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: half),
                    child: CustomPaint(
                      size: Size((_count - 1) * _spacing, height),
                      painter: _RulerPainter(
                        count: _count,
                        spacing: _spacing,
                        majorEvery: widget.majorEvery,
                        labelOf: (i) => _valueOf(i).round().toString(),
                        minorColor: c.borderInput,
                        majorColor: c.textSecondary,
                        labelStyle: t.caption.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
              // Marca central: el valor elegido. No captura toques, para
              // poder arrastrar la regla también por el centro.
              IgnorePointer(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: ElsaBorderWidth.focus * 2,
                    height: ElsaSpace.space8,
                    decoration: BoxDecoration(
                      color: c.borderBrand,
                      borderRadius: ElsaRadius.fullAll,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter({
    required this.count,
    required this.spacing,
    required this.majorEvery,
    required this.labelOf,
    required this.minorColor,
    required this.majorColor,
    required this.labelStyle,
  });

  final int count;
  final double spacing;
  final int majorEvery;
  final String Function(int i) labelOf;
  final Color minorColor;
  final Color majorColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final minor = Paint()
      ..color = minorColor
      ..strokeWidth = ElsaBorderWidth.defaultWidth
      ..strokeCap = StrokeCap.round;
    final major = Paint()
      ..color = majorColor
      ..strokeWidth = ElsaBorderWidth.stepper
      ..strokeCap = StrokeCap.round;
    final half = majorEvery.isEven ? majorEvery ~/ 2 : 0;

    for (var i = 0; i < count; i++) {
      final x = i * spacing;
      final isMajor = i % majorEvery == 0;
      final isHalf = !isMajor && half > 0 && i % half == 0;
      final length = isMajor
          ? ElsaSpace.space6
          : isHalf
          ? ElsaSpace.space4
          : ElsaSpace.space3;
      canvas.drawLine(
        Offset(x, ElsaSpace.space1),
        Offset(x, ElsaSpace.space1 + length),
        isMajor ? major : minor,
      );
      if (isMajor) {
        final text = TextPainter(
          text: TextSpan(text: labelOf(i), style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        text.paint(
          canvas,
          Offset(x - text.width / 2, ElsaSpace.space8 + ElsaSpace.space1),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.count != count ||
      old.spacing != spacing ||
      old.majorEvery != majorEvery ||
      old.minorColor != minorColor ||
      old.majorColor != majorColor ||
      old.labelStyle != labelStyle;
}
