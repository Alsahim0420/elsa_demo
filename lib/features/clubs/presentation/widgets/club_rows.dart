import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club.dart';
import '../../domain/entities/club_content.dart';
import '../bloc/club_search/club_search_bloc.dart' show ClubMore;
import 'club_actions.dart';
import 'club_texts.dart';

/// Separación entre bloques de las pantallas de clubes.
const clubGap = SizedBox(height: ElsaSpace.space4);

/// Club de «Mis clubes», sugeridos o de la búsqueda.
class ClubRow extends StatelessWidget {
  const ClubRow({super.key, required this.club});

  final Club club;

  @override
  Widget build(BuildContext context) => ElsaMediaListItem(
    title: club.name,
    detail: clubRowDetail(context.strings, club),
    image: clubImage(club.logoUrl),
    onTap: () => openClub(context, club),
  );
}

/// Evento: «dom 13 dic · Parque Simón Bolívar».
class ClubEventRow extends StatelessWidget {
  const ClubEventRow({super.key, required this.event});

  final ClubEvent event;

  @override
  Widget build(BuildContext context) => ElsaMediaListItem(
    title: event.name,
    titleMaxLines: 3,
    date: context.strings.clubEventRow(event.startsAt, event.place),
    onTap: () =>
        Navigator.of(context)
            .pushNamed(AppRoutes.clubEvent, arguments: ClubEventArgs(event.id)),
  );
}

/// Esqueletos de una lista que carga.
class ClubListSkeleton extends StatelessWidget {
  const ClubListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      ElsaSkeletonListItem(),
      clubGap,
      ElsaSkeletonListItem(),
      clubGap,
      ElsaSkeletonListItem(),
    ],
  );
}

/// Vacío o error de CLUB-023: estado y, debajo, un botón a todo el ancho.
class ClubState extends StatelessWidget {
  const ClubState.empty({
    super.key,
    required this.title,
    required this.message,
    this.icon = ElsaIcons.usersThree,
    this.actionLabel,
    this.onAction,
  }) : kind = ElsaScreenStateKind.empty;

  const ClubState.error({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  }) : kind = ElsaScreenStateKind.error,
       icon = ElsaIcons.x;

  final ElsaScreenStateKind kind;
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ElsaScreenState(kind: kind, icon: icon, title: title, message: message),
      if (actionLabel != null) ...[
        clubGap,
        ElsaButton(label: actionLabel!, expand: true, onPressed: onAction),
      ],
    ],
  );
}

/// Final de una lista por páginas: carga la siguiente o deja reintentar.
class ClubListEnd extends StatelessWidget {
  const ClubListEnd({
    super.key,
    required this.cursor,
    required this.more,
    required this.onMore,
  });

  final String? cursor;
  final ClubMore more;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    if (more == ClubMore.failure) {
      return ElsaListFooter.message(
        message: s.clubsMoreError,
        actionLabel: s.retry,
        onAction: onMore,
      );
    }
    if (cursor == null) return const SizedBox.shrink();
    return ElsaLoadMore(key: ValueKey(cursor), onVisible: onMore);
  }
}
