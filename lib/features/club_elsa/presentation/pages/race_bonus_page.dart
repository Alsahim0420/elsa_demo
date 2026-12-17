import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
import '../bloc/race_bonus/race_bonus_bloc.dart';
import '../widgets/club_elsa_texts.dart';

/// Bono de carrera (CLB-018): elegir carrera, confirmar (diálogo) y ver el
/// código. Sin cupo: aviso con la fecha del próximo cupo.
class RaceBonusPage extends StatelessWidget {
  const RaceBonusPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) => sl<RaceBonusBloc>()..add(const RaceBonusStarted()),
      child: BlocConsumer<RaceBonusBloc, RaceBonusState>(
        listenWhen: (a, b) => a.noticeId != b.noticeId,
        listener: (context, state) => showElsaToast(
          context,
          message: s.clubFailure(state.notice),
          status: ElsaStatus.danger,
        ),
        builder: (context, state) => ElsaPageScaffold(
          title: s.clubElsaRaceBonus,
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            ClubStatus.initial || ClubStatus.loading => const Column(
              children: [ElsaSkeletonListItem(), ElsaSkeletonListItem()],
            ),
            ClubStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.clubElsaErrorTitle,
              message: s.clubElsaLoadFailed,
              actionLabel: s.retry,
              onAction: () =>
                  context.read<RaceBonusBloc>().add(const RaceBonusStarted()),
            ),
            ClubStatus.ready => _Content(state: state),
          },
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final RaceBonusState state;

  Future<void> _confirm(BuildContext context, BonusRace race, int cost) async {
    final s = context.strings;
    final bloc = context.read<RaceBonusBloc>();
    final yes = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: s.clubElsaBonusConfirmTitle,
        message: s.clubElsaBonusConfirmMessage(race.name, cost),
        primaryLabel: s.clubElsaConfirmRedeem,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: s.cancel,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    );
    if (yes ?? false) bloc.add(const RaceBonusIssueRequested());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final offer = state.offer!;
    final club = sl<ClubBalanceBloc>().state;
    final now = sl<ClubClock>()();
    final code = state.code;
    final block = PerkRules.bonusBlock(
      pro: club.pro,
      balance: club.balance ?? ClubBalance.empty,
      offer: offer,
      now: now,
    );

    if (code != null && now.isBefore(code.nextAvailableAt)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.clubElsaBonusCode, style: t.titleSection),
          const SizedBox(height: ElsaSpace.space1),
          Text(
            s.clubElsaBonusFor(code.race.name),
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaCouponCode(
            code: code.code,
            caption: s.clubElsaValidUntil(code.validUntil),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaButton(
            label: s.clubElsaCopyCode,
            icon: ElsaIcons.copy,
            expand: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code.code));
              if (context.mounted) {
                showElsaToast(context, message: s.clubElsaCodeCopied);
              }
            },
          ),
          const SizedBox(height: ElsaSpace.space3),
          Text(
            s.clubElsaNextBonus(code.nextAvailableAt),
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
        ],
      );
    }

    if (block == PerkBlock.notPro) {
      return ElsaScreenState(
        kind: ElsaScreenStateKind.noPermission,
        icon: ElsaIcons.lock,
        title: s.clubElsaOnlyPro,
        message: s.clubElsaBonusLocked,
        actionLabel: s.clubElsaKnowPro,
        onAction: () => requestPro(context, ProFeature.clubBenefits),
      );
    }
    if (block == PerkBlock.level) {
      return ElsaScreenState(
        kind: ElsaScreenStateKind.noPermission,
        icon: ElsaIcons.lock,
        title: s.clubElsaRaceBonus,
        message: s.clubElsaBonusLocked,
      );
    }
    if (block == PerkBlock.soldOut) {
      return ElsaScreenState(
        kind: ElsaScreenStateKind.empty,
        icon: ElsaIcons.hourglass,
        title: s.clubElsaBonusSoldOut,
        message: s.clubElsaBonusSoldOutMessage(
          offer.nextQuotaAt ?? DateTime(now.year, now.month + 1),
        ),
      );
    }

    final race = state.selectedRace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.clubElsaBonusIntro(offer.amount), style: t.bodyMd),
        const SizedBox(height: ElsaSpace.space1),
        Text(
          s.clubElsaBonusCost(offer.cost),
          style: t.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space4),
        for (final r in offer.races) ...[
          ElsaSelectableCard(
            title: r.name,
            body: s.mediumDate(r.date),
            selected: r.id == state.selected,
            onTap: () =>
                context.read<RaceBonusBloc>().add(RaceBonusRaceSelected(r.id)),
          ),
          const SizedBox(height: ElsaSpace.space2),
        ],
        if (block == PerkBlock.points) ...[
          const SizedBox(height: ElsaSpace.space2),
          ElsaNotice(
            message: s.clubElsaInsufficient,
            kind: ElsaNoticeKind.warning,
          ),
        ],
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(
          label: s.clubElsaBonusRedeem(offer.cost),
          expand: true,
          loading: state.issuing,
          onPressed: race == null || block != null || state.issuing
              ? null
              : () => _confirm(context, race, offer.cost),
        ),
      ],
    );
  }
}
