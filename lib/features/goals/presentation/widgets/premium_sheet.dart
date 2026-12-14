import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Para qué se pide Premium: cambia el título y lo que compara la hoja.
enum PremiumReason {
  /// «Mueve tus entrenos» (reprogramar, objetivos e Inicio).
  move,

  /// «Envía tus entrenos al dispositivo» (ACT-005).
  sendToDevice,

  /// Entrar a más clubes de los que deja el plan Free.
  joinClubs,

  /// Ver el ranking de un reto completo.
  fullRanking,
}

/// Hoja Premium. Devuelve `true` con «Quiero ser Premium»; «Quizás luego» o
/// la X la cierran sin nada.
Future<bool> showPremiumSheet(
  BuildContext context, {
  PremiumReason reason = PremiumReason.move,
}) async {
  final wants = await showElsaModal<bool>(
    context: context,
    builder: (_) => PremiumSheet(reason: reason),
  );
  return wants ?? false;
}

class PremiumSheet extends StatelessWidget {
  const PremiumSheet({super.key, this.reason = PremiumReason.move});

  final PremiumReason reason;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    final (title, message, free, premium) = switch (reason) {
      PremiumReason.move => (
        s.premiumTitle,
        s.premiumMessage,
        s.tierFreeBody,
        s.tierPremiumBody,
      ),
      PremiumReason.sendToDevice => (
        s.premiumSendTitle,
        s.premiumSendMessage,
        s.tierFreeSendBody,
        s.tierPremiumSendBody,
      ),
      PremiumReason.joinClubs => (
        s.premiumClubsTitle,
        s.premiumClubsMessage,
        s.tierFreeClubsBody,
        s.tierPremiumClubsBody,
      ),
      PremiumReason.fullRanking => (
        s.premiumRankingTitle,
        s.premiumRankingMessage,
        s.tierFreeRankingBody,
        s.tierPremiumRankingBody,
      ),
    };
    return ElsaModal(
      title: title,
      closeLabel: s.close,
      onClose: () => nav.pop(false),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElsaBadge(label: s.badgePremium, status: ElsaStatus.success),
          const SizedBox(height: ElsaSpace.space3),
          Text(message, style: t.bodySm.copyWith(color: c.textSecondary)),
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            rows: [
              ElsaListRow(label: s.tierFree, value: free),
              ElsaListRow(label: s.tierPremium, value: premium),
            ],
          ),
        ],
      ),
      actions: [
        ElsaButton(
          label: s.wantPremium,
          expand: true,
          onPressed: () => nav.pop(true),
        ),
        Center(
          child: ElsaLinkArrow(
            label: s.seePremium,
            onPressed: () => showElsaToast(
              context,
              message: s.comingSoon,
              status: ElsaStatus.info,
            ),
          ),
        ),
        ElsaButton(
          label: s.maybeLater,
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: () => nav.pop(false),
        ),
      ],
    );
  }
}
