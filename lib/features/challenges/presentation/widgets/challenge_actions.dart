import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../social/domain/entities/social_post.dart';
import '../../../social/presentation/widgets/social_dialogs.dart';
import '../../domain/entities/challenge.dart';
import '../bloc/challenge_actions/challenge_actions_bloc.dart';
import '../bloc/challenge_detail/challenge_detail_bloc.dart' show ChallengeTab;
import '../bloc/challenge_progress/challenge_progress_bloc.dart';
import 'challenge_texts.dart';

Future<void> confirmLeaveChallenge(BuildContext context, Challenge c) async {
  final s = context.strings;
  final actions = context.read<ChallengeActionsBloc>();
  if (await confirmSocial(
    context,
    title: s.challengeLeaveTitle,
    message: s.challengeLeaveBody,
    confirm: s.challengeLeaveConfirm,
  )) {
    actions.add(ChallengeLeft(c));
  }
}

Future<void> confirmCloseChallenge(
  BuildContext context,
  Challenge c,
  Club? club,
) async {
  final s = context.strings;
  final actions = context.read<ChallengeActionsBloc>();
  if (await confirmSocial(
    context,
    title: s.challengeCloseTitle,
    message: s.challengeCloseBody,
    confirm: s.challengeCloseConfirm,
  )) {
    actions.add(ChallengeCloseRequested(c, club));
  }
}

/// Publicar la meta cumplida: la publicación y su visibilidad las maneja el
/// feed.
Future<void> shareChallenge(BuildContext context, Challenge c) {
  final s = context.strings;
  final score = c.progress.score;
  return Navigator.of(context).pushNamed(
    AppRoutes.composePost,
    arguments: ComposePostArgs(
      achievement: PostAchievement(
        id: 'challenge-${c.id}',
        title: s.challengeShareTitle(challengeName(s, c)),
        sport: switch (c.sport) {
          GoalSport.cycling => PostSport.cycling,
          GoalSport.running => PostSport.running,
        },
        figures: switch (c.goal.scoreMetric) {
          ChallengeMetric.time => ActivityFigures(
            minutes: (score * 60).round(),
          ),
          ChallengeMetric.elevation => ActivityFigures(
            elevationM: score.round(),
          ),
          _ => ActivityFigures(distanceKm: score),
        },
      ),
    ),
  );
}

enum _AfterGoal { share, ranking }

/// Celebración de la meta cumplida (propuesta: Penpot no la trae).
class _CelebrationSheet extends StatelessWidget {
  const _CelebrationSheet({required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    final c = challenge;
    return ElsaModal(
      title: s.challengeReached,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        children: [
          ElsaCelebration(semanticLabel: s.challengeCelebrationImage),
          const SizedBox(height: ElsaSpace.space4),
          Text(
            s.challengeCelebrationBody(
              challengeName(s, c),
              c.goal.metric == ChallengeMetric.outings
                  ? s.challengeOutings(c.progress.value.round())
                  : challengeScore(s, c, c.progress.score),
            ),
            textAlign: TextAlign.center,
            style: context.elsaText.bodySm.copyWith(
              color: context.elsaColors.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        ElsaButton(
          label: s.challengeShare,
          expand: true,
          onPressed: () => nav.pop(_AfterGoal.share),
        ),
        ElsaButton(
          label: s.challengeSeeRanking,
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: () => nav.pop(_AfterGoal.ranking),
        ),
      ],
    );
  }
}

/// Avisos de [ChallengeActionsBloc] y celebraciones de
/// [ChallengeProgressBloc]. Va una sola vez, en el contenedor de Inicio:
/// así se ven en cualquier pantalla.
class ChallengeActionsListener extends StatelessWidget {
  const ChallengeActionsListener({super.key, required this.child});

  final Widget child;

  void _onNotice(BuildContext context, ChallengeActionsState state) {
    final s = context.strings;
    final (message, ok) = switch (state.notice!) {
      ChallengeNotice.joined => (s.challengeJoinedToast, true),
      ChallengeNotice.left => (s.challengeLeftToast, true),
      ChallengeNotice.enrolled => (s.challengeEnrolled(state.name), true),
      ChallengeNotice.closed => (s.challengeClosedToast, true),
      ChallengeNotice.offline => (s.challengeOffline, false),
      ChallengeNotice.full => (s.challengeFullToast, false),
      ChallengeNotice.over => (s.challengeOverToast, false),
      ChallengeNotice.forbidden => (s.challengeForbidden, false),
      ChallengeNotice.actionFailed => (s.challengeActionFailed, false),
    };
    showElsaToast(
      context,
      message: message,
      status: ok ? ElsaStatus.success : ElsaStatus.danger,
    );
  }

  Future<void> _celebrate(BuildContext context, Challenge c) async {
    final progress = context.read<ChallengeProgressBloc>();
    final next = await showElsaModal<_AfterGoal>(
      context: context,
      builder: (_) => _CelebrationSheet(challenge: c),
    );
    if (context.mounted) {
      switch (next) {
        case _AfterGoal.share:
          await shareChallenge(context, c);
        case _AfterGoal.ranking:
          await Navigator.of(context).pushNamed(
            AppRoutes.challenge,
            arguments: ChallengeArgs(c.id, tab: ChallengeTab.ranking),
          );
        case null:
          break;
      }
    }
    progress.add(const ChallengeCelebrationClosed());
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ChallengeActionsBloc, ChallengeActionsState>(
        listenWhen: (a, b) => a.noticeId != b.noticeId,
        listener: _onNotice,
      ),
      BlocListener<ChallengeProgressBloc, ChallengeProgressState>(
        listenWhen: (a, b) =>
            b.celebrating != null && a.celebrating?.id != b.celebrating?.id,
        listener: (context, state) => _celebrate(context, state.celebrating!),
      ),
    ],
    child: child,
  );
}
