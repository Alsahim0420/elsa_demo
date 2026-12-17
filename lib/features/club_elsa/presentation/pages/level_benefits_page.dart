import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../domain/entities/club_elsa.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../../domain/usecases/club_elsa_usecases.dart';
import '../bloc/club_balance/club_balance_bloc.dart';
import '../bloc/club_status.dart';
import '../bloc/level_benefits/level_benefits_bloc.dart';
import '../widgets/club_elsa_texts.dart';

/// Beneficios de nivel (CLB-019): los de mi nivel con su estado y los de
/// los demás niveles. La salida gratis se reclama aquí (hoja con código).
class LevelBenefitsPage extends StatelessWidget {
  const LevelBenefitsPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<ClubBalanceBloc>()),
        BlocProvider(
          create: (_) =>
              sl<LevelBenefitsBloc>()..add(const LevelBenefitsStarted()),
        ),
      ],
      child: BlocListener<LevelBenefitsBloc, LevelBenefitsState>(
        listenWhen: (a, b) =>
            a.claimedId != b.claimedId || a.noticeId != b.noticeId,
        listener: (context, state) {
          final code = state.ride?.code;
          if (code != null && state.claimedId > 0 && !state.claiming) {
            _showRide(context, state.ride!);
          } else if (state.notice != null) {
            showElsaToast(
              context,
              message: s.clubFailure(state.notice),
              status: ElsaStatus.danger,
            );
          }
        },
        child: ElsaPageScaffold(
          title: s.clubElsaLevelBenefits,
          onToggleTheme: onToggleTheme,
          body: BlocBuilder<ClubBalanceBloc, ClubBalanceState>(
            builder: (context, club) =>
                BlocBuilder<LevelBenefitsBloc, LevelBenefitsState>(
                  builder: (context, state) =>
                      _Content(club: club, state: state),
                ),
          ),
        ),
      ),
    );
  }

  static Future<void> _showRide(BuildContext context, FreeRide ride) {
    final s = context.strings;
    return showElsaSheet<void>(
      context: context,
      builder: (sheet) => ElsaSheet(
        title: s.clubElsaFreeRideTitle,
        message: s.clubElsaFreeRideMessage,
        children: [
          ElsaCouponCode(code: ride.code!),
          if (ride.nextAt != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(
              s.clubElsaNextFreeRide(ride.nextAt!),
              style: sheet.elsaText.bodySm.copyWith(
                color: sheet.elsaColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: ElsaSpace.space4),
          ElsaButton(
            label: s.clubElsaCopyCode,
            icon: ElsaIcons.copy,
            expand: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: ride.code!));
              if (sheet.mounted) {
                showElsaToast(sheet, message: s.clubElsaCodeCopied);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.club, required this.state});

  final ClubBalanceState club;
  final LevelBenefitsState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final balance = club.balance;
    if (balance == null || state.status == ClubStatus.loading) {
      return const Column(
        children: [ElsaSkeletonListItem(), ElsaSkeletonListItem()],
      );
    }
    final level = club.level;
    final pro = club.pro;
    final now = sl<ClubClock>()();
    final ride = state.rideOr();
    final rideBlock = PerkRules.freeRideBlock(
      pro: pro,
      level: level,
      ride: ride,
      now: now,
    );

    (String, ElsaStatus, VoidCallback?) status(LevelBenefit b) =>
        switch (b.kind) {
          BenefitKind.freeRide when ride.code != null => (
            s.clubElsaStatusClaimed,
            ElsaStatus.info,
            () => context.read<LevelBenefitsBloc>().add(
              const FreeRideClaimRequested(),
            ),
          ),
          BenefitKind.freeRide when rideBlock == null => (
            s.clubElsaStatusClaim,
            ElsaStatus.success,
            () => context.read<LevelBenefitsBloc>().add(
              const FreeRideClaimRequested(),
            ),
          ),
          BenefitKind.freeRide => (
            s.clubElsaStatusSoon,
            ElsaStatus.warning,
            null,
          ),
          BenefitKind.raceBonus => (
            s.clubElsaStatusSee,
            ElsaStatus.info,
            () => Navigator.of(context).pushNamed(AppRoutes.clubRaceBonus),
          ),
          BenefitKind.redeem when !balance.storeEnabled => (
            s.clubElsaStatusSoon,
            ElsaStatus.warning,
            null,
          ),
          _ => (s.clubElsaStatusActive, ElsaStatus.success, null),
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaLevelProgress(
          level: '${s.clubElsaYourLevel}: ${s.clubElsaLevel(level.number)}',
          points: s.clubElsaLevelPoints(balance.levelPoints),
          value: club.progress.fraction,
          badge: pro ? s.clubElsaProBadge : null,
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (level.benefits.isEmpty)
          Text(
            s.clubElsaNoBenefits,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
        for (final b in level.benefits)
          Builder(
            builder: (context) {
              final (label, kind, onTap) = status(b);
              return ElsaBenefitRow(
                icon: benefitIcon(b.kind),
                title: s.benefit(b),
                locked: !pro,
                status: pro ? label : s.clubElsaOnlyPro,
                statusKind: pro ? kind : ElsaStatus.info,
                onTap: pro
                    ? onTap
                    : () => requestPro(context, ProFeature.clubBenefits),
              );
            },
          ),
        if (!pro) ...[
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: s.clubElsaKnowPro,
            variant: ElsaButtonVariant.outlineBrand,
            expand: true,
            onPressed: () => requestPro(context, ProFeature.clubBenefits),
          ),
        ],
        for (final other in LevelRules.levels)
          if (other.number > level.number && other.benefits.isNotEmpty) ...[
            const SizedBox(height: ElsaSpace.space6),
            Semantics(
              header: true,
              child: Text(
                s.clubElsaBenefitsOfLevel(other.number),
                style: t.titleSection,
              ),
            ),
            Text(
              s.clubElsaFromPoints(other.from),
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
            for (final b in other.benefits)
              ElsaBenefitRow(
                icon: benefitIcon(b.kind),
                title: s.benefit(b),
                locked: true,
              ),
          ],
      ],
    );
  }
}

extension on LevelBenefitsState {
  FreeRide rideOr() => ride ?? const FreeRide();
}
