import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/athlete.dart';
import '../../domain/entities/report_reason.dart';
import '../../domain/entities/social_post.dart';
import '../bloc/post_actions/post_actions_bloc.dart';
import 'social_texts.dart';

/// Pide confirmación en un diálogo; `true` si se acepta.
Future<bool> confirmSocial(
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

/// Seguir es inmediato; dejar de seguir pide confirmación.
Future<void> toggleFollow(BuildContext context, Athlete a) async {
  final s = context.strings;
  final actions = context.read<PostActionsBloc>();
  if (a.isFollowing &&
      !await confirmSocial(
        context,
        title: s.unfollowTitle(a.name),
        message: s.unfollowBody,
        confirm: s.unfollowConfirm,
      )) {
    return;
  }
  actions.add(AthleteFollowChanged(a.id, following: !a.isFollowing));
}

Future<void> confirmBlock(BuildContext context, String id, String name) async {
  final s = context.strings;
  final actions = context.read<PostActionsBloc>();
  if (await confirmSocial(
    context,
    title: s.blockTitle(name),
    message: s.blockBody,
    confirm: s.blockConfirm,
  )) {
    actions.add(AthleteBlockConfirmed(id));
  }
}

Future<void> confirmDeletePost(BuildContext context, SocialPost post) async {
  final s = context.strings;
  final actions = context.read<PostActionsBloc>();
  if (await confirmSocial(
    context,
    title: s.postDeleteTitle,
    message: s.cantUndo,
    confirm: s.postDeleteConfirm,
  )) {
    actions.add(PostDeleted(post.id));
  }
}

/// Motivo del reporte; «Enviar reporte» es la confirmación.
Future<void> reportPost(BuildContext context, SocialPost post) async {
  final actions = context.read<PostActionsBloc>();
  final reason = await showElsaSheet<ReportReason>(
    context: context,
    builder: (_) => const _ReportSheet(),
  );
  if (reason != null) actions.add(PostReported(post.id, reason));
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet();

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  ReportReason? _reason;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    // En pantallas bajas o con letra grande la hoja se desplaza.
    return SingleChildScrollView(
      child: ElsaSheet(
        title: s.reportTitle,
        message: s.reportBody,
        children: [
          for (final e in reportReasonOptions(s).entries)
            ElsaSelectableCard(
              title: e.value,
              selected: e.key == _reason,
              onTap: () => setState(() => _reason = e.key),
            ),
          ElsaButton(
            label: s.reportSend,
            expand: true,
            onPressed: _reason == null
                ? null
                : () => Navigator.of(context).pop(_reason),
          ),
          ElsaButton(
            label: s.cancel,
            variant: ElsaButtonVariant.textBrand,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Muestra los avisos de [PostActionsBloc]. Va una sola vez, en el
/// contenedor de Inicio: así el aviso (y «Deshacer») se ve aunque la
/// pantalla donde se tocó ya se haya cerrado.
class PostActionsListener extends StatelessWidget {
  const PostActionsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<PostActionsBloc, PostActionsState>(
        listenWhen: (a, b) => a.noticeId != b.noticeId,
        listener: (context, state) {
          final s = context.strings;
          final actions = context.read<PostActionsBloc>();
          final postId = state.postId;
          final (message, ok) = switch (state.notice!) {
            PostNotice.likeFailed => (s.likeFailed, false),
            PostNotice.followFailed => (s.followFailed, false),
            PostNotice.hidden => (s.postHidden, true),
            PostNotice.deleted => (s.postDeleted, true),
            PostNotice.deleteFailed => (s.postDeleteFailed, false),
            PostNotice.visibilitySaved => (s.visibilitySaved, true),
            PostNotice.reported => (s.reported, true),
            PostNotice.blocked => (s.blocked, true),
            PostNotice.actionFailed => (s.actionFailed, false),
          };
          showElsaToast(
            context,
            message: message,
            status: ok ? ElsaStatus.success : ElsaStatus.danger,
            actionLabel: postId == null ? null : s.undo,
            onAction: postId == null
                ? null
                : () => actions.add(PostHideUndone(postId)),
          );
        },
        child: child,
      );
}
