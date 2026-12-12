import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club.dart';
import '../bloc/club_search/club_search_bloc.dart';
import '../widgets/club_rows.dart';
import '../widgets/club_texts.dart';

/// Buscar clubes (propuesto: Penpot no lo trae): nombre o ciudad, deporte y
/// páginas.
class ClubSearchPage extends StatelessWidget {
  const ClubSearchPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ClubSearchBloc>()..add(const ClubSearchStarted()),
    child: _SearchView(onToggleTheme: onToggleTheme),
  );
}

class _SearchView extends StatelessWidget {
  const _SearchView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ClubSearchBloc>();
    final state = context.watch<ClubSearchBloc>().state;
    final clubs = state.clubs;
    return ElsaPageScaffold(
      title: s.clubsSearch,
      onToggleTheme: onToggleTheme,
      scrollable: false,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: ElsaPageScaffold.contentPadding.copyWith(bottom: 0),
            sliver: SliverToBoxAdapter(
              child: ElsaTextField(
                semanticLabel: s.clubsSearchHint,
                placeholder: s.clubsSearchHint,
                textInputAction: TextInputAction.search,
                onChanged: (q) => bloc.add(ClubSearchQueryChanged(q)),
              ),
            ),
          ),
          // Trae su propio margen y se desliza hasta los bordes.
          SliverPadding(
            padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space4),
            sliver: SliverToBoxAdapter(
              child: ElsaChipTabs<ClubSport?>(
                options: {
                  null: s.feedFilterAll,
                  for (final x in ClubSport.values) x: clubSportLabel(s, x),
                },
                selected: state.sport,
                semanticLabel: s.clubSportLabel,
                onChanged: (x) => bloc.add(ClubSearchSportChanged(x)),
              ),
            ),
          ),
          SliverPadding(
            padding: ElsaPageScaffold.contentPadding.copyWith(top: 0),
            sliver: switch (state.status) {
              ClubSearchStatus.loading => const SliverToBoxAdapter(
                child: ClubListSkeleton(),
              ),
              ClubSearchStatus.failure => SliverToBoxAdapter(
                child: ClubState.error(
                  title: s.clubsError,
                  message: s.clubsErrorBody,
                  actionLabel: s.retry,
                  onAction: () => bloc.add(const ClubSearchStarted()),
                ),
              ),
              ClubSearchStatus.ready when clubs.isEmpty => SliverToBoxAdapter(
                child: ClubState.empty(
                  icon: ElsaIcons.magnifyingGlass,
                  title: s.clubsSearchEmpty,
                  message: s.clubsSearchEmptyBody,
                ),
              ),
              ClubSearchStatus.ready => SliverList.builder(
                itemCount: clubs.length + 1,
                itemBuilder: (_, i) => i == clubs.length
                    ? ClubListEnd(
                        cursor: state.cursor,
                        more: state.more,
                        onMore: () => bloc.add(const ClubSearchMoreRequested()),
                      )
                    : Padding(
                        key: ValueKey(clubs[i].id),
                        padding: const EdgeInsets.only(
                          bottom: ElsaSpace.space4,
                        ),
                        child: ClubRow(club: clubs[i]),
                      ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
