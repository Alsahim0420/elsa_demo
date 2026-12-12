import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/my_clubs/my_clubs_bloc.dart';
import '../widgets/club_rows.dart';

/// Pestaña Comunidad (CLUB-022): mis clubes y los sugeridos. Buscar y crear
/// club van al final (propuesto).
class ClubsTab extends StatelessWidget {
  const ClubsTab({super.key});

  Future<void> _refresh(BuildContext context) {
    final bloc = context.read<MyClubsBloc>();
    final done = bloc.stream
        .firstWhere((s) => s.refreshing)
        .then((_) => bloc.stream.firstWhere((s) => !s.refreshing));
    bloc.add(const MyClubsRefreshed());
    return done;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final bloc = context.read<MyClubsBloc>();
    final state = context.watch<MyClubsBloc>().state;
    final mine = state.mine;
    final suggested = state.suggested;
    Widget title(String text) =>
        Semantics(header: true, child: Text(text, style: t.titleSection));

    return BlocListener<MyClubsBloc, MyClubsState>(
      listenWhen: (a, b) => a.refreshFailedId != b.refreshFailedId,
      listener: (context, _) => showElsaToast(
        context,
        message: s.feedRefreshFailed,
        status: ElsaStatus.danger,
      ),
      child: ElsaRefresh(
        onRefresh: () => _refresh(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: ElsaPageScaffold.contentPadding,
          children: switch (state.status) {
            MyClubsStatus.loading => const [ClubListSkeleton()],
            MyClubsStatus.failure => [
              ClubState.error(
                title: s.clubsError,
                message: s.clubsErrorBody,
                actionLabel: s.retry,
                onAction: () => bloc.add(const MyClubsStarted()),
              ),
            ],
            MyClubsStatus.ready => [
              title(s.clubsMine),
              clubGap,
              if (mine.isEmpty) ...[
                Text(
                  s.homeNoClubs,
                  style: t.bodySm.copyWith(
                    color: context.elsaColors.textSecondary,
                  ),
                ),
                clubGap,
              ],
              for (final c in mine) ...[
                ClubRow(key: ValueKey('mine-${c.id}'), club: c),
                clubGap,
              ],
              if (suggested.isNotEmpty) ...[
                title(s.clubsSuggested),
                clubGap,
                for (final c in suggested) ...[
                  ClubRow(key: ValueKey('suggested-${c.id}'), club: c),
                  clubGap,
                ],
              ],
              ElsaButton(
                label: s.clubsSearch,
                variant: ElsaButtonVariant.outlineBrand,
                expand: true,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.clubSearch),
              ),
              const SizedBox(height: ElsaSpace.space2),
              ElsaButton(
                label: s.clubsCreate,
                variant: ElsaButtonVariant.textBrand,
                expand: true,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.clubForm),
              ),
            ],
          },
        ),
      ),
    );
  }
}
