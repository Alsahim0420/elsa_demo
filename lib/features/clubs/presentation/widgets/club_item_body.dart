import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../bloc/club_event/club_event_bloc.dart' show ClubItemStatus;
import 'club_rows.dart';

/// Estados de un evento o un reto: carga, error, ya no existe y contenido.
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
