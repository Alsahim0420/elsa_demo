import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../challenges/presentation/widgets/challenge_sheets.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_query.dart';
import 'event_texts.dart';

/// Hoja «Deporte» (EVT-003): «Ciclismo · 2», «Running · 2».
Future<Set<EventSport>?> pickEventSports(
  BuildContext context, {
  required Set<EventSport> selected,
  required Map<EventSport, int> counts,
}) {
  final s = context.strings;
  return pickChallengeOptions<EventSport>(
    context,
    title: s.eventSport,
    selected: selected,
    options: {
      for (final x in EventSport.values)
        x: s.eventOptionCount(eventSportLabel(s, x), counts[x] ?? 0),
    },
  );
}

/// Hoja «Ubicación» (EVT-003): «Buscar ciudad…», casillas y «Cerca de mí»
/// (propuesto: pide la ubicación).
Future<Set<String>?> pickEventCities(
  BuildContext context, {
  required Set<String> selected,
  required List<String> cities,
  required VoidCallback onNearby,
}) => showElsaModal<Set<String>>(
  context: context,
  builder: (_) =>
      _CitiesSheet(selected: selected, cities: cities, onNearby: onNearby),
);

class _CitiesSheet extends StatefulWidget {
  const _CitiesSheet({
    required this.selected,
    required this.cities,
    required this.onNearby,
  });

  final Set<String> selected;
  final List<String> cities;
  final VoidCallback onNearby;

  @override
  State<_CitiesSheet> createState() => _CitiesSheetState();
}

class _CitiesSheetState extends State<_CitiesSheet> {
  late final Set<String> _selected = {...widget.selected};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    final q = _query.trim().toLowerCase();
    return ElsaModal(
      title: s.eventLocation,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaTextField.search(
            semanticLabel: s.eventSearchCity,
            placeholder: s.eventSearchCity,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: ElsaSpace.space2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaTextLink(
              label: s.eventNearMe,
              onPressed: () {
                nav.pop();
                widget.onNearby();
              },
            ),
          ),
          for (final c in widget.cities)
            if (q.isEmpty || c.toLowerCase().contains(q))
              ElsaCheckbox(
                value: _selected.contains(c),
                label: c,
                onChanged: (v) =>
                    setState(() => v ? _selected.add(c) : _selected.remove(c)),
              ),
        ],
      ),
      actions: [
        ElsaButton(
          label: s.challengeApply,
          expand: true,
          onPressed: () => nav.pop(_selected),
        ),
        ElsaButton(
          label: s.challengeClearFilters,
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: () => nav.pop(<String>{}),
        ),
      ],
    );
  }
}

/// Lo que devuelve la hoja «Fecha».
typedef EventDates = ({DateTime? from, DateTime? to});

/// Hoja «Fecha» (EVT-003): «Desde», «Hasta» y 30 días, 3 meses, 6 meses.
Future<EventDates?> pickEventDates(
  BuildContext context, {
  DateTime? from,
  DateTime? to,
}) => showElsaModal<EventDates>(
  context: context,
  builder: (_) => _DatesSheet(from: from, to: to),
);

class _DatesSheet extends StatefulWidget {
  const _DatesSheet({this.from, this.to});

  final DateTime? from;
  final DateTime? to;

  @override
  State<_DatesSheet> createState() => _DatesSheetState();
}

class _DatesSheetState extends State<_DatesSheet> {
  late final _from = TextEditingController(text: _text(widget.from));
  late final _to = TextEditingController(text: _text(widget.to));
  EventRange? _range;

  static String _text(DateTime? d) => d == null
      ? ''
      : '${d.day.toString().padLeft(2, '0')}/'
            '${d.month.toString().padLeft(2, '0')}/${d.year}';

  static DateTime? _parse(String v) {
    final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(v.trim());
    return m == null
        ? null
        : DateTime(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  void _pick(EventRange r) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = switch (r) {
      EventRange.days30 => today.add(const Duration(days: 30)),
      EventRange.months3 => DateTime(today.year, today.month + 3, today.day),
      EventRange.months6 => DateTime(today.year, today.month + 6, today.day),
    };
    setState(() {
      _range = r;
      _from.text = _text(today);
      _to.text = _text(end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    return ElsaModal(
      title: s.eventDateFilter,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaDateField(
            controller: _from,
            label: s.eventFrom,
            onChanged: (_) => setState(() => _range = null),
          ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaDateField(
            controller: _to,
            label: s.eventTo,
            onChanged: (_) => setState(() => _range = null),
          ),
          const SizedBox(height: ElsaSpace.space3),
          Wrap(
            spacing: ElsaSpace.space2,
            children: [
              for (final (r, label) in [
                (EventRange.days30, s.eventDays30),
                (EventRange.months3, s.eventMonths3),
                (EventRange.months6, s.eventMonths6),
              ])
                ElsaChip(
                  label: label,
                  selected: _range == r,
                  onSelected: (_) => _pick(r),
                ),
            ],
          ),
        ],
      ),
      actions: [
        ElsaButton(
          label: s.challengeApply,
          expand: true,
          onPressed: () =>
              nav.pop((from: _parse(_from.text), to: _parse(_to.text))),
        ),
        ElsaButton(
          label: s.challengeClearFilters,
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: () => nav.pop((from: null, to: null)),
        ),
      ],
    );
  }
}

/// Hoja «Ordenar por» (EVT-003).
Future<EventSort?> pickEventSort(BuildContext context, EventSort selected) {
  final s = context.strings;
  return showElsaSheet<EventSort>(
    context: context,
    builder: (sheet) => ElsaSheet(
      title: s.eventSortBy,
      children: [
        ElsaOptionGroup<EventSort>(
          options: {
            EventSort.soonest: s.eventSoonest,
            EventSort.popular: s.eventPopular,
          },
          selected: selected,
          semanticLabel: s.eventSortBy,
          onChanged: (v) => Navigator.of(sheet).pop(v),
        ),
      ],
    ),
  );
}
