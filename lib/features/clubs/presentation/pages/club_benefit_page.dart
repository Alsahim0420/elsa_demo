import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../events/presentation/widgets/event_rows.dart';
import '../../domain/entities/club_content.dart';
import '../bloc/club_benefit/club_benefit_bloc.dart';
import '../widgets/club_rows.dart';

/// «Has participado en 3 eventos del Elsa Club» y su beneficio (CLUB-034).
class ClubBenefitPage extends StatelessWidget {
  const ClubBenefitPage({super.key, required this.args, this.onToggleTheme});

  final ClubArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ClubBenefitBloc>()..add(ClubBenefitStarted(args.clubId)),
    child: BlocBuilder<ClubBenefitBloc, ClubBenefitState>(
      builder: (context, state) {
        final s = context.strings;
        final p = state.participation;
        return ElsaPageScaffold(
          title: args.name,
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            ClubBenefitLoad.loading => const ClubListSkeleton(),
            ClubBenefitLoad.failure => ClubState.error(
              title: s.clubBenefitError,
              message: s.clubsErrorBody,
              actionLabel: s.retry,
              onAction: () => context.read<ClubBenefitBloc>().add(
                ClubBenefitStarted(args.clubId),
              ),
            ),
            ClubBenefitLoad.ready => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.clubParticipation(state.events.length, args.name),
                  style: context.elsaText.bodySm,
                ),
                clubGap,
                for (final e in state.events) ...[EventRow(event: e), clubGap],
                if (p.benefit case final b?) _Benefit(benefit: b),
              ],
            ),
          },
        );
      },
    ),
  );
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.benefit});

  final ClubBenefit benefit;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final b = benefit;
    final (label, status) = switch (b.status) {
      ClubBenefitStatus.unlocked => (s.clubBenefitUnlocked, ElsaStatus.success),
      ClubBenefitStatus.locked => (s.clubBenefitLocked, ElsaStatus.info),
      ClubBenefitStatus.redeemed => (s.clubBenefitRedeemed, ElsaStatus.success),
      ClubBenefitStatus.soldOut => (s.clubBenefitSoldOut, ElsaStatus.warning),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElsaCtaCard(
          icon: ElsaIcons.medal,
          title: b.title,
          body: s.clubBenefitBody(b.eventsRequired, b.expiresAt),
          actionLabel: b.status == ClubBenefitStatus.unlocked
              ? s.clubBenefitOpen
              : null,
          onAction: () => Navigator.of(context).pushNamed(
            AppRoutes.clubBenefitCode,
            arguments: ClubBenefitCodeArgs(b.title),
          ),
        ),
        clubGap,
        ElsaBadge(label: label, status: status),
      ],
    );
  }
}

/// Código para redimir el beneficio (CLUB-035). El QR es el mismo hueco de
/// Penpot: uno de verdad necesita un paquete.
class ClubBenefitCodePage extends StatelessWidget {
  const ClubBenefitCodePage({
    super.key,
    required this.args,
    this.onToggleTheme,
  });

  final ClubBenefitCodeArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    return ElsaPageScaffold(
      title: args.title,
      onToggleTheme: onToggleTheme,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(args.title, textAlign: TextAlign.center, style: t.titleSection),
          clubGap,
          Center(child: ElsaCodePanel(label: s.clubQr)),
          clubGap,
          Text(
            s.clubQrBody,
            textAlign: TextAlign.center,
            style: t.bodySm.copyWith(color: context.elsaColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
