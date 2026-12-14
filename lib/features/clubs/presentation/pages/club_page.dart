import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../challenges/domain/entities/challenge.dart';
import '../../../challenges/presentation/widgets/challenge_texts.dart';
import '../../domain/entities/club.dart';
import '../../domain/entities/club_content.dart';
import '../../domain/services/club_permissions.dart';
import '../bloc/club_actions/club_actions_bloc.dart';
import '../bloc/club_content_form/club_content_form_bloc.dart'
    show ClubContentKind;
import '../bloc/club_detail/club_detail_bloc.dart';
import '../widgets/club_actions.dart';
import '../widgets/club_rows.dart';
import '../widgets/club_texts.dart';

/// Un club por dentro (CLUB-023, 026, 027, 030 y 031). Lo que se muestra
/// sale de `ClubPermissions`.
class ClubPage extends StatelessWidget {
  const ClubPage({super.key, required this.args, this.onToggleTheme});

  final ClubArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<ClubDetailBloc>()
              ..add(ClubDetailStarted(args.clubId, section: args.section)),
      ),
      BlocProvider.value(value: sl<ClubActionsBloc>()),
    ],
    child: _ClubView(args: args, onToggleTheme: onToggleTheme),
  );
}

enum _MenuOption { members, invite, edit, delete }

class _ClubView extends StatelessWidget {
  const _ClubView({required this.args, this.onToggleTheme});

  final ClubArgs args;
  final VoidCallback? onToggleTheme;

  static Map<_MenuOption, String> _options(AppStrings s, Club c) => {
    if (ClubPermissions.can(c, ClubAction.viewMembers))
      _MenuOption.members: s.clubMembersTitle,
    if (ClubPermissions.can(c, ClubAction.invite))
      _MenuOption.invite: s.clubInvite,
    if (ClubPermissions.can(c, ClubAction.edit)) _MenuOption.edit: s.clubEdit,
    if (ClubPermissions.can(c, ClubAction.delete))
      _MenuOption.delete: s.clubDelete,
  };

  Future<void> _menu(
    BuildContext context,
    BuildContext anchor,
    Club club,
  ) async {
    final choice = await showElsaContextMenu<_MenuOption>(
      context: context,
      anchor: anchor,
      items: [
        for (final e in _options(context.strings, club).entries)
          ElsaContextMenuItem(value: e.key, label: e.value),
      ],
    );
    if (choice == null || !context.mounted) return;
    final nav = Navigator.of(context);
    switch (choice) {
      case _MenuOption.members:
        await nav.pushNamed(
          AppRoutes.clubMembers,
          arguments: ClubArgs(club.id, name: club.name),
        );
      case _MenuOption.invite:
        context.read<ClubActionsBloc>().add(ClubInviteRequested(club));
      case _MenuOption.edit:
        await nav.pushNamed(
          AppRoutes.clubForm,
          arguments: ClubFormArgs(clubId: club.id),
        );
      case _MenuOption.delete:
        await confirmDeleteClub(context, club);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ClubDetailBloc>();
    return BlocConsumer<ClubDetailBloc, ClubDetailState>(
      listenWhen: (a, b) =>
          a.status != b.status && b.status == ClubDetailStatus.deleted,
      // Eliminado: fuera de su pantalla y de lo que esté encima.
      listener: (context, _) {
        final route = ModalRoute.of(context);
        if (route != null && route.isActive) {
          Navigator.of(context).popUntil((r) => r == route);
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final club = state.club;
        final menu =
            club != null &&
            state.status == ClubDetailStatus.ready &&
            _options(s, club).isNotEmpty;
        return ElsaPageScaffold(
          title: club?.name ?? args.name,
          scrollable: false,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (menu)
                Builder(
                  builder: (anchor) => ElsaIconButton(
                    icon: ElsaIcons.dotsThreeOutline,
                    semanticLabel: s.moreOptions,
                    onPressed: () => _menu(context, anchor, club),
                  ),
                ),
              if (onToggleTheme != null)
                ElsaThemeToggle(onPressed: onToggleTheme!),
            ],
          ),
          body: CustomScrollView(
            slivers: switch (state.status) {
              ClubDetailStatus.loading || ClubDetailStatus.deleted => const [
                _Box(child: ClubListSkeleton()),
              ],
              ClubDetailStatus.failure => [
                _Box(
                  child: ClubState.error(
                    title: s.clubErrorTitle,
                    message: s.clubErrorBody,
                    actionLabel: s.retry,
                    onAction: () => bloc.add(ClubDetailStarted(args.clubId)),
                  ),
                ),
              ],
              ClubDetailStatus.gone => [
                _Box(
                  child: ClubState.error(
                    title: s.clubGoneTitle,
                    message: s.clubGoneBody,
                  ),
                ),
              ],
              ClubDetailStatus.ready => _content(context, state, club!),
            },
          ),
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    ClubDetailState state,
    Club club,
  ) {
    final s = context.strings;
    final bloc = context.read<ClubDetailBloc>();
    final actions = context.read<ClubActionsBloc>();
    bool can(ClubAction a) => ClubPermissions.can(club, a);
    final canJoin =
        club.standing == ClubStanding.none ||
        club.standing == ClubStanding.rejected;
    return [
      _Box(
        bottom: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElsaClubHeader(
              name: club.name,
              detail: clubHeaderDetail(s, club),
              image: clubImage(club.logoUrl),
            ),
            clubGap,
            if (club.description.isNotEmpty) ...[
              Text(
                club.description,
                style: context.elsaText.bodySm.copyWith(
                  color: context.elsaColors.textSecondary,
                ),
              ),
              clubGap,
            ],
          ],
        ),
      ),
      // Trae su propio margen y se desliza hasta los bordes.
      if (can(ClubAction.viewContent))
        SliverToBoxAdapter(
          child: ElsaChipTabs<ClubSection?>(
            options: {
              ClubSection.events: s.clubEvents,
              ClubSection.challenges: s.clubChallenges,
              // El chat es otra pantalla (CLUB-029).
              null: s.clubChat,
              ClubSection.highlights: s.clubHighlights,
            },
            selected: state.section,
            semanticLabel: s.clubSections,
            onChanged: (x) {
              if (x != null) return bloc.add(ClubSectionSelected(x));
              if (!can(ClubAction.chat)) {
                return showElsaToast(
                  context,
                  message: s.clubChatMembersOnly,
                  status: ElsaStatus.info,
                );
              }
              Navigator.of(context).pushNamed(
                AppRoutes.clubChat,
                arguments: ClubArgs(club.id, name: club.name),
              );
            },
          ),
        ),
      _Box(
        top: can(ClubAction.viewContent) ? ElsaSpace.space4 : 0,
        bottom: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.section == ClubSection.events &&
                can(ClubAction.seeBenefits) &&
                club.attendedEvents > 0) ...[
              ElsaListGroup(
                rows: [
                  ElsaListRow(
                    label: s.clubParticipationRow(
                      club.attendedEvents,
                      club.benefitsAvailable,
                    ),
                    value: '',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.clubBenefit,
                      arguments: ClubArgs(club.id, name: club.name),
                    ),
                  ),
                ],
              ),
              clubGap,
            ],
            if (can(ClubAction.reviewRequests) &&
                state.requests.isNotEmpty) ...[
              ElsaRequestsCard(
                title: s.clubRequests(state.requests.length),
                acceptLabel: s.clubAccept,
                rejectLabel: s.clubReject,
                rows: [
                  for (final r in state.requests)
                    ElsaRequestRow(
                      name: r.person.name,
                      onAccept: () => actions.add(
                        ClubRequestAnswered(club, r, accept: true),
                      ),
                      onReject: () => confirmRejectRequest(context, club, r),
                    ),
                ],
              ),
              clubGap,
            ],
            if (club.standing == ClubStanding.requested) ...[
              ElsaNotice(
                message: s.clubRequestSent(club.name),
                kind: ElsaNoticeKind.info,
              ),
              clubGap,
              ElsaButton(
                label: s.clubCancelRequest,
                variant: ElsaButtonVariant.text,
                expand: true,
                onPressed: () => actions.add(ClubRequestCancelled(club)),
              ),
            ],
            if (club.standing == ClubStanding.rejected) ...[
              ElsaNotice(
                message: s.clubRequestRejected(club.name),
                kind: ElsaNoticeKind.warning,
              ),
              clubGap,
            ],
          ],
        ),
      ),
      if (can(ClubAction.viewContent))
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
          sliver: _Section(state: state, club: club),
        ),
      _Box(
        top: 0,
        child: canJoin
            ? ElsaButton(
                label: club.isPrivate ? s.clubRequest : s.clubJoin,
                expand: true,
                onPressed: () => actions.add(ClubJoinRequested(club)),
              )
            : state.section == ClubSection.events && can(ClubAction.leave)
            ? ElsaButton(
                label: s.clubLeave,
                variant: ElsaButtonVariant.text,
                expand: true,
                onPressed: () => confirmLeaveClub(context, club),
              )
            : const SizedBox.shrink(),
      ),
    ];
  }
}

/// Bloque con los márgenes de la pantalla.
class _Box extends StatelessWidget {
  const _Box({
    required this.child,
    this.top = ElsaSpace.space4,
    this.bottom = ElsaSpace.space6,
  });

  final Widget child;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.fromLTRB(
      ElsaSpace.space4,
      top,
      ElsaSpace.space4,
      bottom,
    ),
    sliver: SliverToBoxAdapter(child: child),
  );
}

/// Contenido de la sección elegida. Quien administra ve el botón de crear:
/// principal si está vacía (CLUB-030 y 031) y de contorno al final de la
/// lista (propuesto).
class _Section extends StatelessWidget {
  const _Section({required this.state, required this.club});

  final ClubDetailState state;
  final Club club;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ClubDetailBloc>();
    final section = state.section;
    switch (state.statusOf(section)) {
      case ClubSectionStatus.idle || ClubSectionStatus.loading:
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: ElsaSpace.space4),
            child: ClubListSkeleton(),
          ),
        );
      case ClubSectionStatus.failure:
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: ElsaSpace.space4),
            child: ClubState.error(
              title: s.clubSectionError,
              message: s.clubsErrorBody,
              actionLabel: s.retry,
              onAction: () => bloc.add(const ClubSectionRetried()),
            ),
          ),
        );
      case ClubSectionStatus.ready:
        break;
    }

    void form(ClubContentKind kind) => Navigator.of(context).pushNamed(
      AppRoutes.clubContentForm,
      arguments: ClubContentFormArgs(kind, club.id),
    );
    final (
      List<Widget> rows,
      VoidCallback open,
      ClubAction action,
      String create,
      IconData icon,
      String title,
      String body,
      String adminBody,
    ) = switch (section) {
      ClubSection.events => (
        [
          for (final e in state.events)
            ClubEventRow(key: ValueKey(e.id), event: e),
        ],
        () => form(ClubContentKind.event),
        ClubAction.createEvent,
        s.clubCreateEvent,
        ElsaIcons.calendarDots,
        s.clubNoEvents,
        s.clubNoEventsBody,
        s.clubNoEventsAdmin,
      ),
      ClubSection.challenges => (
        [
          for (final c in state.challenges)
            _ChallengeRow(key: ValueKey(c.id), challenge: c),
        ],
        () => Navigator.of(context).pushNamed(
          AppRoutes.challengeForm,
          arguments: ChallengeFormArgs(club.id),
        ),
        ClubAction.createChallenge,
        s.clubCreateChallenge,
        ElsaIcons.flagBanner,
        s.clubNoChallenges,
        s.clubNoChallengesBody,
        s.clubNoChallengesAdmin,
      ),
      ClubSection.highlights => (
        [
          for (final h in state.highlights)
            _Highlight(key: ValueKey(h.id), highlight: h),
        ],
        () => form(ClubContentKind.highlight),
        ClubAction.publishHighlight,
        s.clubNewHighlight,
        ElsaIcons.star,
        s.clubNoHighlights,
        s.clubNoHighlightsBody,
        s.clubNoHighlightsAdmin,
      ),
    };
    final canCreate = ClubPermissions.can(club, action);

    final items = <Widget>[
      if (rows.isEmpty)
        ClubState.empty(
          icon: icon,
          title: title,
          message: canCreate ? adminBody : body,
          actionLabel: canCreate ? create : null,
          onAction: open,
        )
      else ...[
        if (canCreate && section == ClubSection.highlights)
          _CreateButton(label: create, onPressed: open),
        ...rows,
        if (canCreate && section != ClubSection.highlights)
          _CreateButton(label: create, onPressed: open),
      ],
    ];
    return SliverMainAxisGroup(
      slivers: [
        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (_, i) => Padding(
            key: items[i].key,
            padding: const EdgeInsets.only(bottom: ElsaSpace.space4),
            child: items[i],
          ),
        ),
        if (section == ClubSection.highlights)
          SliverList.list(
            children: [
              ClubListEnd(
                cursor: state.cursor,
                more: state.more,
                onMore: () => bloc.add(const ClubHighlightsMoreRequested()),
              ),
            ],
          ),
      ],
    );
  }
}

class _CreateButton extends StatelessWidget {
  const _CreateButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ElsaButton(
    label: label,
    variant: ElsaButtonVariant.outlineBrand,
    expand: true,
    onPressed: onPressed,
  );
}

class _ChallengeRow extends StatelessWidget {
  const _ChallengeRow({super.key, required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = challenge;
    return ElsaMediaListItem(
      title: challengeName(s, c),
      detail:
          '${s.clubDateRange(c.start, c.end)}\n'
          '${s.clubGoal(challengeAmount(s, c, c.groupGoal ?? c.goal.amount))}',
      onTap: () =>
          Navigator.of(context)
              .pushNamed(AppRoutes.challenge, arguments: ChallengeArgs(c.id)),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({super.key, required this.highlight});

  final ClubHighlight highlight;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final h = highlight;
    final pinned = h.pinned ? s.clubPinned : null;
    return switch (h.kind) {
      ClubHighlightKind.text => ElsaHighlightCard.text(
        text: h.text,
        pinned: pinned,
      ),
      ClubHighlightKind.photo => ElsaHighlightCard.photo(
        text: h.text,
        panelLabel: s.clubPhoto,
        pinned: pinned,
        image: clubImage(h.photoUrl),
      ),
      ClubHighlightKind.route => ElsaHighlightCard.route(
        text: h.text,
        panelLabel: s.clubRouteMap,
        pinned: pinned,
      ),
    };
  }
}
