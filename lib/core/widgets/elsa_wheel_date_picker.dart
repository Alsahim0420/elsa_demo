import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_text_field.dart';

/// Selector de fecha con tres ruedas (día · mes · año). No viene de Penpot:
/// es una propuesta para no escribir la fecha a mano.
///
/// Arriba, la fecha elegida en grande ([describe]) y una línea opcional
/// debajo ([caption], p. ej. la edad); abajo, las ruedas, que se ajustan a
/// la opción más cercana y vibran suave en cada paso. Tocar una opción que
/// no está en el centro la elige. Los días se ajustan al mes y la fecha
/// nunca sale de [firstDate]…[lastDate].
///
/// Mientras [value] es `null` se muestra [initialDate] atenuado y [hint].
class ElsaWheelDatePicker extends StatefulWidget {
  const ElsaWheelDatePicker({
    super.key,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.initialDate,
    required this.onChanged,
    required this.monthLabels,
    required this.describe,
    required this.dayLabel,
    required this.monthLabel,
    required this.yearLabel,
    this.label,
    this.caption,
    this.hint,
    this.errorText,
  });

  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Dónde empiezan las ruedas si no hay valor.
  final DateTime initialDate;
  final ValueChanged<DateTime> onChanged;

  /// Los 12 meses, como se ven en la rueda.
  final List<String> monthLabels;

  /// Fecha en texto, en grande («14 de marzo de 1990»).
  final String Function(DateTime date) describe;

  /// Línea bajo la fecha («36 años»).
  final String Function(DateTime date)? caption;

  /// Nombres de las ruedas para lectores de pantalla.
  final String dayLabel;
  final String monthLabel;
  final String yearLabel;

  final String? label;

  /// Texto mientras no hay valor.
  final String? hint;
  final String? errorText;

  @override
  State<ElsaWheelDatePicker> createState() => _ElsaWheelDatePickerState();
}

enum _Wheel { day, month, year }

class _ElsaWheelDatePickerState extends State<ElsaWheelDatePicker> {
  static const _itemExtent = ElsaSize.controlMd;
  static const _visibleItems = 5;

  late DateTime _date;
  late final FixedExtentScrollController _day;
  late final FixedExtentScrollController _month;
  late final FixedExtentScrollController _year;

  /// Las ruedas se mueven por código: no avisan.
  bool _syncing = false;

  static int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

  @override
  void initState() {
    super.initState();
    _date = _clamp(widget.value ?? widget.initialDate);
    _day = FixedExtentScrollController(initialItem: _date.day - 1);
    _month = FixedExtentScrollController(initialItem: _date.month - 1);
    _year = FixedExtentScrollController(
      initialItem: _date.year - widget.firstDate.year,
    );
  }

  @override
  void didUpdateWidget(ElsaWheelDatePicker old) {
    super.didUpdateWidget(old);
    final value = widget.value;
    if (value != null && !DateUtils.isSameDay(value, _date)) {
      _date = _clamp(value);
      _syncWheels();
    }
  }

  @override
  void dispose() {
    _day.dispose();
    _month.dispose();
    _year.dispose();
    super.dispose();
  }

  DateTime _clamp(DateTime d) {
    final day = DateUtils.dateOnly(d);
    if (day.isBefore(widget.firstDate)) return widget.firstDate;
    if (day.isAfter(widget.lastDate)) return widget.lastDate;
    return day;
  }

  /// Pone las ruedas en [_date] (tras ajustar días o límites).
  void _syncWheels() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncing = true;
      for (final (controller, item) in [
        (_year, _date.year - widget.firstDate.year),
        (_month, _date.month - 1),
        (_day, _date.day - 1),
      ]) {
        if (controller.hasClients && controller.selectedItem != item) {
          controller.jumpToItem(item);
        }
      }
      _syncing = false;
    });
  }

  void _onSelected(_Wheel wheel, int index) {
    if (_syncing) return;
    var year = _date.year, month = _date.month, day = _date.day;
    switch (wheel) {
      case _Wheel.day:
        day = index + 1;
      case _Wheel.month:
        month = index + 1;
      case _Wheel.year:
        year = widget.firstDate.year + index;
    }
    final maxDay = _daysIn(year, month);
    final wanted = DateTime(year, month, day > maxDay ? maxDay : day);
    final next = _clamp(wanted);
    if (next != wanted || next.day != day) _syncWheels();
    if (DateUtils.isSameDay(next, _date) && widget.value != null) return;
    setState(() => _date = next);
    HapticFeedback.selectionClick();
    widget.onChanged(next);
  }

  void _pick(FixedExtentScrollController controller, int index) {
    if (ElsaMotion.reduce(context)) {
      controller.jumpToItem(index);
    } else {
      controller.animateToItem(
        index,
        duration: ElsaMotion.fast,
        curve: ElsaMotion.standard,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final chosen = widget.value != null;
    final error = widget.errorText;
    final years = widget.lastDate.year - widget.firstDate.year + 1;
    final caption = widget.caption?.call(_date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) ...[
          ElsaFieldLabel(widget.label!, error: error != null),
          const SizedBox(height: ElsaSpace.space2),
        ],
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.bgSurface,
            borderRadius: ElsaRadius.lgAll,
            border: Border.all(
              color: error != null ? c.statusDangerFg : c.borderInput,
              width: ElsaBorderWidth.defaultWidth,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ElsaSpace.space3),
            child: Column(
              children: [
                AnimatedOpacity(
                  opacity: chosen ? 1 : ElsaOpacity.inactive,
                  duration: ElsaMotion.durationOf(context, ElsaMotion.fast),
                  child: Column(
                    children: [
                      Text(
                        widget.describe(_date),
                        style: t.titleSection,
                        textAlign: TextAlign.center,
                      ),
                      if (caption != null) ...[
                        const SizedBox(height: ElsaSpace.space1),
                        Text(
                          caption,
                          style: t.bodySm.copyWith(color: c.textBrand),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!chosen && widget.hint != null) ...[
                  const SizedBox(height: ElsaSpace.space1),
                  ExcludeSemantics(
                    child: Text(
                      widget.hint!,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
                const SizedBox(height: ElsaSpace.space3),
                SizedBox(
                  height: _itemExtent * _visibleItems,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Franja de la opción elegida.
                      Container(
                        height: _itemExtent,
                        decoration: BoxDecoration(
                          color: c.bgSurfaceRaised,
                          borderRadius: ElsaRadius.mdAll,
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _wheel(
                              label: widget.dayLabel,
                              controller: _day,
                              count: _daysIn(_date.year, _date.month),
                              labelOf: (i) => '${i + 1}',
                              selected: _date.day - 1,
                              onSelected: (i) => _onSelected(_Wheel.day, i),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: _wheel(
                              label: widget.monthLabel,
                              controller: _month,
                              count: 12,
                              labelOf: (i) => widget.monthLabels[i],
                              selected: _date.month - 1,
                              onSelected: (i) => _onSelected(_Wheel.month, i),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: _wheel(
                              label: widget.yearLabel,
                              controller: _year,
                              count: years,
                              labelOf: (i) => '${widget.firstDate.year + i}',
                              selected: _date.year - widget.firstDate.year,
                              onSelected: (i) => _onSelected(_Wheel.year, i),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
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

  Widget _wheel({
    required String label,
    required FixedExtentScrollController controller,
    required int count,
    required String Function(int) labelOf,
    required int selected,
    required ValueChanged<int> onSelected,
  }) {
    final c = context.elsaColors;
    final t = context.elsaText;
    int clampIndex(int i) => i.clamp(0, count - 1);
    return Semantics(
      label: label,
      value: labelOf(clampIndex(selected)),
      increasedValue: labelOf(clampIndex(selected + 1)),
      decreasedValue: labelOf(clampIndex(selected - 1)),
      onIncrease: () => _pick(controller, clampIndex(selected + 1)),
      onDecrease: () => _pick(controller, clampIndex(selected - 1)),
      child: ExcludeSemantics(
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: _itemExtent,
          physics: const FixedExtentScrollPhysics(),
          diameterRatio: 1.6,
          overAndUnderCenterOpacity: ElsaOpacity.inactive,
          onSelectedItemChanged: onSelected,
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: count,
            builder: (context, i) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _pick(controller, i),
              child: Center(
                child: Text(
                  labelOf(i),
                  style: i == selected
                      ? t.bodySmBold.copyWith(color: c.textPrimary)
                      : t.bodySm.copyWith(color: c.textSecondary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
