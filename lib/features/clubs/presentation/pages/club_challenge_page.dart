import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/services/club_permissions.dart';
import '../bloc/club_actions/club_actions_bloc.dart';
import '../bloc/club_challenge/club_challenge_bloc.dart';
import '../widgets/club_item_body.dart';
import '../widgets/club_rows.dart';
import '../widgets/club_texts.dart';

/// Reto del club (RET-010 y 014).
class ClubChallengePage extends StatelessWidget {
  const ClubChallengePage({super.key, required this.args, this.onToggleTheme});

  final ClubChallengeArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<ClubChallengeDetailBloc>()
          ..add(ClubChallengeDetailStarted(args.challengeId)),
    child: BlocBuilder<ClubChallengeDetailBloc, ClubChallengeDetailState>(
      builder: (context, state) => ElsaPageScaffold(
        title: context.strings.clubChallengeTitle,
        onToggleTheme: onToggleTheme,
        body: ClubItemBody(
          status: state.status,
          onRetry: () => context.read<ClubChallengeDetailBloc>().add(
            ClubChallengeDetailStarted(args.challengeId),
          ),
          builder: (context) => _Challenge(state: state),
        ),
      ),
    ),
  );
}

class _Challenge extends StatelessWidget {
  const _Challenge({required this.state});

  final ClubChallengeDetailState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = state.challenge!;
    final now = DateTime.now();
    final over = c.isOver(now);
    final canJoin = ClubPermissions.can(state.club!, ClubAction.participate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(challengeName(s, c), style: t.titleSection),
        ),
        clubGap,
        if (c.description.isNotEmpty) ...[
          Text(
            c.description,
            style: t.bodySm.copyWith(color: context.elsaColors.textSecondary),
          ),
          clubGap,
        ],
        ElsaListGroup(
          rows: [
            ElsaListRow(
              label: s.clubChallengeDates,
              value: s.clubDateRange(c.start, c.end),
            ),
            ElsaListRow(
              label: s.clubChallengeGoal,
              value: s.clubGoalDetail(
                metricLabel(s, c.metric),
                challengeAmount(s, c, c.goal),
              ),
            ),
            ElsaListRow(
              label: s.clubChallengeLeft,
              value: s.clubDaysLeft(c.daysLeft(now), over: over),
            ),
          ],
        ),
        clubGap,
        ElsaProgressBar(
          value: c.elapsed(now),
          label: s.clubChallengeElapsed,
          muted: true,
        ),
        clubGap,
        if (c.joined) ...[
          ElsaProgressBar(
            value: c.myFraction,
            label: s.clubChallengeMine,
            valueLabel: s.clubProgress(
              c.myProgress,
              challengeAmount(s, c, c.goal),
            ),
          ),
          clubGap,
        ],
        ElsaProgressBar(
          value: c.groupFraction,
          label: s.clubChallengeGroup,
          valueLabel: s.clubProgress(
            c.groupProgress,
            challengeAmount(s, c, c.groupGoal),
          ),
        ),
        clubGap,
        if (over)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaBadge(label: s.clubFinished, status: ElsaStatus.info),
          )
        else if (!c.joined && canJoin)
          ElsaButton(
            label: s.clubParticipate,
            expand: true,
            onPressed: () => sl<ClubActionsBloc>().add(ClubChallengeJoined(c)),
          ),
      ],
    );
  }
}
