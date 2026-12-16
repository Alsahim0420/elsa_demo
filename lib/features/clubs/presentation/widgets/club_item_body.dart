import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import 'club_rows.dart';

/// Estado de un elemento que se abre (un reto).
enum ClubItemStatus { loading, ready, failure, gone }

/// Estados de un reto: carga, error, ya no existe y contenido.
class ClubItemBody extends StatelessWidget {
  const ClubItemBody({
    super.key,
    required this.status,
    required this.onRetry,
    required this.builder,
  });

  final ClubItemStatus status;
  final VoidCallback onRetry;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return switch (status) {
      ClubItemStatus.loading => const ClubListSkeleton(),
      ClubItemStatus.failure => ClubState.error(
        title: s.clubItemError,
        message: s.clubsErrorBody,
        actionLabel: s.retry,
        onAction: onRetry,
      ),
      ClubItemStatus.gone => ClubState.error(
        title: s.clubItemGone,
        message: s.clubGoneBody,
      ),
      ClubItemStatus.ready => builder(context),
    };
  }
}
