import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../challenges/domain/entities/challenge.dart';
import '../../../challenges/presentation/widgets/challenge_texts.dart';
import '../bloc/my_clubs/my_clubs_bloc.dart';
import 'club_actions.dart';
import 'club_rows.dart';
import 'club_texts.dart' show clubImage;

/// «Tus clubes» y «Retos» de Inicio (CLUB-021), o la invitación a ver los
/// sugeridos. Si no se pudieron cargar no se ve: Comunidad deja reintentar.
class ClubsHomeSection extends StatelessWidget {
  const ClubsHomeSection({
    super.key,
    required this.onOpenCommunity,
    required this.onOpenChallenges,
  });

  final VoidCallback onOpenCommunity;
  final VoidCallback onOpenChallenges;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final state = context.watch<MyClubsBloc>().state;
    if (state.status == MyClubsStatus.failure) return const SizedBox.shrink();
    if (state.status == MyClubsStatus.loading) {
      return const Padding(
        padding: EdgeInsets.only(bottom: ElsaSpace.space4),
        child: ElsaSkeletonListItem(),
      );
    }
    final clubs = state.mine;
    final challenge = state.activeChallenge;
    Widget title(String text) =>
        Semantics(header: true, child: Text(text, style: t.titleSection));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title(s.homeClubsTitle),
        clubGap,
        if (clubs.isEmpty) ...[
          Text(
            s.homeNoClubs,
            style: t.bodySm.copyWith(color: context.elsaColors.textSecondary),
          ),
          clubGap,
          ElsaButton(
            label: s.homeSuggestedClubs,
            variant: ElsaButtonVariant.outlineBrand,
            expand: true,
            onPressed: onOpenCommunity,
          ),
        ] else ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in clubs) ...[
                  if (c != clubs.first) const SizedBox(width: ElsaSpace.space3),
                  ElsaClubTile(
                    name: c.name,
                    image: clubImage(c.logoUrl),
                    onTap: () => openClub(context, c),
                  ),
                ],
              ],
            ),
          ),
          clubGap,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaLinkArrow(
              label: s.homeClubsAll,
              onPressed: onOpenCommunity,
            ),
          ),
        ],
        clubGap,
        title(s.homeChallengesTitle),
        clubGap,
        if (challenge != null) ...[
          _ActiveChallenge(challenge: challenge),
          clubGap,
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ElsaLinkArrow(
            label: s.homeChallengesAll,
            onPressed: onOpenChallenges,
          ),
        ),
        clubGap,
      ],
    );
  }
}

class _ActiveChallenge extends StatelessWidget {
  const _ActiveChallenge({required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = challenge;
    return ElsaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space3,
      ),
      onTap: () =>
          Navigator.of(context)
              .pushNamed(AppRoutes.challenge, arguments: ChallengeArgs(c.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(challengeName(s, c), style: context.elsaText.titleMd),
          const SizedBox(height: ElsaSpace.space3),
          ElsaProgressBar(
            value: c.fraction,
            label: s.clubChallengeMine,
            valueLabel: challengeProgressLabel(s, c),
          ),
        ],
      ),
    );
  }
}
