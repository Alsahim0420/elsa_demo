import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_elsa.dart';
import '../bloc/club_status.dart';
import '../bloc/referrals/referrals_bloc.dart';
import '../widgets/club_elsa_texts.dart';

enum _Tab { invite, mine }

/// Referidos (CLB-022): invitar con mi enlace y ver a quién invité. Sin
/// paquete para compartir, «Compartir enlace» copia el enlace.
class ReferralsPage extends StatefulWidget {
  const ReferralsPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  State<ReferralsPage> createState() => _ReferralsPageState();
}

class _ReferralsPageState extends State<ReferralsPage> {
  _Tab _tab = _Tab.invite;

  static Future<void> _copy(BuildContext context, String link) async {
    final s = context.strings;
    await Clipboard.setData(ClipboardData(text: link));
    if (context.mounted) showElsaToast(context, message: s.clubElsaLinkCopied);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) => sl<ReferralsBloc>()..add(const ReferralsStarted()),
      child: BlocConsumer<ReferralsBloc, ReferralsState>(
        listenWhen: (a, b) => a.copyId != b.copyId,
        listener: (context, state) {
          final link = state.info?.link;
          if (link != null) _copy(context, link);
        },
        builder: (context, state) => ElsaPageScaffold(
          title: s.clubElsaInvite,
          onToggleTheme: widget.onToggleTheme,
          body: switch (state.status) {
            ClubStatus.initial || ClubStatus.loading => const Column(
              children: [ElsaSkeleton(height: 200), ElsaSkeletonListItem()],
            ),
            ClubStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.clubElsaErrorTitle,
              message: s.clubElsaLoadFailed,
              actionLabel: s.retry,
              onAction: () =>
                  context.read<ReferralsBloc>().add(const ReferralsStarted()),
            ),
            ClubStatus.ready => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElsaSegmented<_Tab>(
                  options: {
                    _Tab.invite: s.clubElsaTabInvite,
                    _Tab.mine: s.clubElsaTabMyReferrals,
                  },
                  selected: _tab,
                  semanticLabel: s.clubElsaInvite,
                  onChanged: (x) => setState(() => _tab = x),
                ),
                const SizedBox(height: ElsaSpace.space4),
                switch (_tab) {
                  _Tab.invite => _Invite(info: state.info!, onCopy: _copy),
                  _Tab.mine => _Mine(info: state.info!),
                },
              ],
            ),
          },
        ),
      ),
    );
  }
}

class _Invite extends StatelessWidget {
  const _Invite({required this.info, required this.onCopy});

  final ReferralInfo info;
  final Future<void> Function(BuildContext, String) onCopy;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ElsaReferralCard(
      title: s.clubElsaReferralCardTitle,
      message: s.clubElsaReferralMessage,
      link: info.link,
      rewards: [
        for (final p in ReferralPlan.values)
          if (info.rewards[p] != null)
            (s.referralPlan(p), s.clubElsaSigned(info.rewards[p]!)),
      ],
      actionLabel: s.clubElsaShareLink,
      onShare: () => context.read<ReferralsBloc>().add(
        ReferralShareRequested(s.clubElsaShareText(info.link)),
      ),
      copyLabel: s.clubElsaCopy,
      onCopy: () => onCopy(context, info.link),
    );
  }
}

class _Mine extends StatelessWidget {
  const _Mine({required this.info});

  final ReferralInfo info;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    if (info.referrals.isEmpty) {
      return ElsaScreenState(
        kind: ElsaScreenStateKind.empty,
        icon: ElsaIcons.usersThree,
        title: s.clubElsaNoReferralsTitle,
        message: s.clubElsaNoReferralsMessage,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.clubElsaReferralsSummary(info.paidCount, info.earned),
          style: t.titleMd,
        ),
        const SizedBox(height: ElsaSpace.space2),
        for (final r in info.referrals)
          ElsaPointsMovementRow(
            title: r.name,
            detail: [
              s.clubElsaRegisteredOn(r.registeredAt),
              if (r.plan != null) s.referralPlan(r.plan!),
            ].join(' · '),
            points: r.paid
                ? s.clubElsaSigned(r.points)
                : s.clubElsaReferralPending,
            positive: r.paid,
            icon: ElsaIcons.handHeart,
          ),
      ],
    );
  }
}
