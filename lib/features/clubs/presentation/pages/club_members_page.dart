import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club.dart';
import '../../domain/entities/club_member.dart';
import '../../domain/services/club_permissions.dart';
import '../bloc/club_actions/club_actions_bloc.dart';
import '../bloc/club_members/club_members_bloc.dart';
import '../widgets/club_actions.dart';
import '../widgets/club_rows.dart';
import '../widgets/club_texts.dart';

/// Miembros del club (propuesto: Penpot no lo trae): búsqueda y, para quien
/// administra, cambiar el rol o expulsar.
class ClubMembersPage extends StatelessWidget {
  const ClubMembersPage({super.key, required this.args, this.onToggleTheme});

  final ClubArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<ClubMembersBloc>()..add(ClubMembersStarted(args.clubId)),
      ),
      BlocProvider.value(value: sl<ClubActionsBloc>()),
    ],
    child: _MembersView(args: args, onToggleTheme: onToggleTheme),
  );
}

class _MembersView extends StatelessWidget {
  const _MembersView({required this.args, this.onToggleTheme});

  final ClubArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ClubMembersBloc>();
    final state = context.watch<ClubMembersBloc>().state;
    final members = state.members;
    return ElsaPageScaffold(
      title: s.clubMembersTitle,
      onToggleTheme: onToggleTheme,
      scrollable: false,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: ElsaPageScaffold.contentPadding.copyWith(
              bottom: ElsaSpace.space4,
            ),
            sliver: SliverToBoxAdapter(
              child: ElsaTextField(
                semanticLabel: s.clubMembersSearch,
                placeholder: s.clubMembersSearch,
                textInputAction: TextInputAction.search,
                onChanged: (q) => bloc.add(ClubMembersQueryChanged(q)),
              ),
            ),
          ),
          SliverPadding(
            padding: ElsaPageScaffold.contentPadding.copyWith(top: 0),
            sliver: switch (state.status) {
              ClubMembersStatus.loading => const SliverToBoxAdapter(
                child: ClubListSkeleton(),
              ),
              ClubMembersStatus.failure => SliverToBoxAdapter(
                child: ClubState.error(
                  title: s.clubMembersError,
                  message: s.clubsErrorBody,
                  actionLabel: s.retry,
                  onAction: () => bloc.add(ClubMembersStarted(args.clubId)),
                ),
              ),
              ClubMembersStatus.ready when members.isEmpty =>
                SliverToBoxAdapter(
                  child: ClubState.empty(
                    title: s.clubMembersEmpty,
                    message: s.clubMembersEmptyBody,
                  ),
                ),
              ClubMembersStatus.ready => SliverList.builder(
                itemCount: members.length + 1,
                itemBuilder: (_, i) => i == members.length
                    ? ClubListEnd(
                        cursor: state.cursor,
                        more: state.more,
                        onMore: () =>
                            bloc.add(const ClubMembersMoreRequested()),
                      )
                    : _MemberRow(
                        key: ValueKey(members[i].person.id),
                        club: state.club!,
                        member: members[i],
                        myId: bloc.myId,
                      ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    super.key,
    required this.club,
    required this.member,
    required this.myId,
  });

  final Club club;
  final ClubMember member;
  final String? myId;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final m = member;
    final name = m.person.name;
    final role = ClubPermissions.canChangeRole(club, m);
    final remove = ClubPermissions.canRemove(club, m, myId: myId);
    return ElsaAthleteRow(
      name: name,
      detail: [
        clubRoleLabel(s, m.role),
        if (m.person.id == myId) s.clubYou,
      ].join(' · '),
      image: clubImage(m.person.photoUrl),
      action: role || remove
          ? Builder(
              builder: (anchor) => ElsaIconButton(
                icon: ElsaIcons.dotsThreeOutline,
                semanticLabel: s.clubMemberOptions(name),
                onPressed: () async {
                  final changeRole = await showElsaContextMenu<bool>(
                    context: context,
                    anchor: anchor,
                    items: [
                      if (role)
                        ElsaContextMenuItem(
                          value: true,
                          label: m.isAdmin
                              ? s.clubRemoveAdmin
                              : s.clubMakeAdmin,
                        ),
                      if (remove)
                        ElsaContextMenuItem(
                          value: false,
                          label: s.clubRemoveMember,
                        ),
                    ],
                  );
                  if (changeRole == null || !context.mounted) return;
                  changeRole
                      ? await confirmRoleChange(context, club, m)
                      : await confirmRemoveMember(context, club, m);
                },
              ),
            )
          : null,
    );
  }
}
