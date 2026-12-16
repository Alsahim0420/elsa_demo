import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../domain/entities/club.dart';
import '../../domain/entities/club_member.dart';
import '../bloc/club_actions/club_actions_bloc.dart';

Future<void> openClub(BuildContext context, Club club) => Navigator.of(context)
    .pushNamed(AppRoutes.club, arguments: ClubArgs(club.id, name: club.name));

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
}) async =>
    await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: title,
        message: message,
        primaryLabel: confirm,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: dialog.strings.cancel,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    ) ??
    false;

/// Salir. El único administrador no puede: se le ofrece asignar a otra
/// persona (CLUB-028).
Future<void> confirmLeaveClub(BuildContext context, Club club) async {
  final s = context.strings;
  final actions = context.read<ClubActionsBloc>();
  if (club.isSoleAdmin) {
    final assign = await _confirm(
      context,
      title: s.clubLeave,
      message: s.clubSoleAdminBody,
      confirm: s.clubAssignAdmin,
    );
    if (assign && context.mounted) {
      await Navigator.of(context).pushNamed(
        AppRoutes.clubMembers,
        arguments: ClubArgs(club.id, name: club.name),
      );
    }
    return;
  }
  if (await _confirm(
    context,
    title: s.clubLeaveTitle(club.name),
    message: s.clubLeaveBody,
    confirm: s.clubLeaveConfirm,
  )) {
    actions.add(ClubLeft(club));
  }
}

Future<void> confirmDeleteClub(BuildContext context, Club club) async {
  final s = context.strings;
  final actions = context.read<ClubActionsBloc>();
  if (await _confirm(
    context,
    title: s.clubDeleteTitle(club.name),
    message: s.clubDeleteBody,
    confirm: s.clubDeleteConfirm,
  )) {
    actions.add(ClubDeleted(club));
  }
}

Future<void> confirmRejectRequest(
  BuildContext context,
  Club club,
  JoinRequest request,
) async {
  final s = context.strings;
  final actions = context.read<ClubActionsBloc>();
  if (await _confirm(
    context,
    title: s.clubRejectTitle(request.person.name),
    message: s.clubRejectBody,
    confirm: s.clubRejectConfirm,
  )) {
    actions.add(ClubRequestAnswered(club, request, accept: false));
  }
}

Future<void> confirmRoleChange(
  BuildContext context,
  Club club,
  ClubMember member,
) async {
  final s = context.strings;
  final actions = context.read<ClubActionsBloc>();
  final name = member.person.name;
  final promote = !member.isAdmin;
  if (await _confirm(
    context,
    title: promote ? s.clubMakeAdminTitle(name) : s.clubRemoveAdminTitle(name),
    message: promote ? s.clubMakeAdminBody : s.clubRemoveAdminBody,
    confirm: s.clubConfirm,
  )) {
    actions.add(
      ClubRoleChanged(club, member, promote ? ClubRole.admin : ClubRole.member),
    );
  }
}

Future<void> confirmRemoveMember(
  BuildContext context,
  Club club,
  ClubMember member,
) async {
  final s = context.strings;
  final actions = context.read<ClubActionsBloc>();
  if (await _confirm(
    context,
    title: s.clubRemoveTitle(member.person.name),
    message: s.clubRemoveBody,
    confirm: s.clubRemoveConfirm,
  )) {
    actions.add(ClubMemberRemoved(club, member));
  }
}

/// Muestra los avisos de [ClubActionsBloc]. Va una sola vez, en el
/// contenedor de Inicio: así se ven aunque la pantalla que los pidió ya se
/// haya cerrado. Copia el enlace de invitación y, al llegar al límite de clubes, abre el
/// muro de Pro: si compra, entra al club.
class ClubActionsListener extends StatelessWidget {
  const ClubActionsListener({super.key, required this.child});

  final Widget child;

  Future<void> _onNotice(BuildContext context, ClubActionsState state) async {
    final s = context.strings;
    final actions = context.read<ClubActionsBloc>();
    final name = state.name;
    if (state.notice == ClubNotice.planLimit) {
      final club = state.club;
      final unlocked = await requestPro(context, ProFeature.clubs);
      if (unlocked && club != null) actions.add(ClubJoinRequested(club));
      return;
    }
    if (state.notice == ClubNotice.invited) {
      await Clipboard.setData(ClipboardData(text: state.link));
      if (!context.mounted) return;
    }
    final (message, ok) = switch (state.notice!) {
      ClubNotice.joined => (s.clubJoined(name), true),
      ClubNotice.requestCancelled => (s.clubRequestCancelled, true),
      ClubNotice.left => (s.clubLeft(name), true),
      ClubNotice.deleted => (s.clubDeleted, true),
      ClubNotice.madeAdmin => (s.clubMadeAdmin(name), true),
      ClubNotice.madeMember => (s.clubMadeMember(name), true),
      ClubNotice.memberRemoved => (s.clubMemberRemoved(name), true),
      ClubNotice.requestAccepted => (s.clubRequestAccepted(name), true),
      ClubNotice.requestRejected => (s.clubRequestDeclined(name), true),
      ClubNotice.invited => (s.clubInvited, true),
      ClubNotice.offline => (s.clubOffline, false),
      ClubNotice.soleAdmin => (s.clubSoleAdminBody, false),
      ClubNotice.forbidden => (s.clubForbidden, false),
      ClubNotice.planLimit ||
      ClubNotice.actionFailed => (s.clubActionFailed, false),
    };
    showElsaToast(
      context,
      message: message,
      status: ok ? ElsaStatus.success : ElsaStatus.danger,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<ClubActionsBloc, ClubActionsState>(
        listenWhen: (a, b) => a.noticeId != b.noticeId,
        listener: _onNotice,
        child: child,
      );
}
