import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../domain/entities/challenge_query.dart';

/// Hojas «Deporte» (RET-008) y «Tipo de meta» (propuesta, igual): casillas,
/// «Aplicar» y «Limpiar filtros». `null` si se cierra sin aplicar.
Future<Set<T>?> pickChallengeOptions<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required Set<T> selected,
}) => showElsaModal<Set<T>>(
  context: context,
  builder: (_) =>
      _ChecksSheet<T>(title: title, options: options, selected: selected),
);

class _ChecksSheet<T> extends StatefulWidget {
  const _ChecksSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final Map<T, String> options;
  final Set<T> selected;

  @override
  State<_ChecksSheet<T>> createState() => _ChecksSheetState<T>();
}

class _ChecksSheetState<T> extends State<_ChecksSheet<T>> {
  late final Set<T> _selected = {...widget.selected};

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    return ElsaModal(
      title: widget.title,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final e in widget.options.entries)
            ElsaCheckbox(
              value: _selected.contains(e.key),
              label: e.value,
              onChanged: (v) => setState(
                () => v ? _selected.add(e.key) : _selected.remove(e.key),
              ),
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
          onPressed: () => nav.pop(<T>{}),
        ),
      ],
    );
  }
}

/// Hoja «Ordenar» (RET-008).
Future<ChallengeSort?> pickChallengeSort(
  BuildContext context,
  ChallengeSort selected,
) => showElsaModal<ChallengeSort>(
  context: context,
  builder: (_) => _SortSheet(selected: selected),
);

class _SortSheet extends StatefulWidget {
  const _SortSheet({required this.selected});

  final ChallengeSort selected;

  @override
  State<_SortSheet> createState() => _SortSheetState();
}

class _SortSheetState extends State<_SortSheet> {
  late ChallengeSort _selected = widget.selected;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    final options = {
      ChallengeSort.forYou: s.challengeSortForYou,
      ChallengeSort.endingSoon: s.challengeSortEnding,
      ChallengeSort.mostPopular: s.challengeSortPopular,
    };
    return ElsaModal(
      title: s.challengeSort,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final e in options.entries) ...[
            if (e.key != ChallengeSort.forYou)
              const SizedBox(height: ElsaSpace.space2),
            ElsaSelectableCard(
              title: e.value,
              selected: e.key == _selected,
              onTap: () => setState(() => _selected = e.key),
            ),
          ],
        ],
      ),
      actions: [
        ElsaButton(
          label: s.challengeApply,
          expand: true,
          onPressed: () => nav.pop(_selected),
        ),
      ],
    );
  }
}

/// Elegir uno de mis clubes (propuesto). Con uno solo no se pregunta.
Future<Club?> pickChallengeClub(
  BuildContext context, {
  required String title,
  required List<Club> clubs,
}) async {
  if (clubs.length == 1) return clubs.single;
  return showElsaModal<Club>(
    context: context,
    builder: (sheet) => ElsaModal(
      title: title,
      closeLabel: sheet.strings.close,
      onClose: () => Navigator.of(sheet).pop(),
      body: ElsaListGroup(
        rows: [
          for (final c in clubs)
            ElsaListRow(
              label: c.name,
              value: '',
              onTap: () => Navigator.of(sheet).pop(c),
            ),
        ],
      ),
    ),
  );
}
