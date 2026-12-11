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
    final send = reason == PremiumReason.sendToDevice;
    return ElsaModal(
      title: send ? s.premiumSendTitle : s.premiumTitle,
      closeLabel: s.close,
      onClose: () => nav.pop(false),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElsaBadge(label: s.badgePremium, status: ElsaStatus.success),
          const SizedBox(height: ElsaSpace.space3),
          Text(
            send ? s.premiumSendMessage : s.premiumMessage,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            rows: [
              ElsaListRow(
                label: s.tierFree,
                value: send ? s.tierFreeSendBody : s.tierFreeBody,
              ),
              ElsaListRow(
                label: s.tierPremium,
                value: send ? s.tierPremiumSendBody : s.tierPremiumBody,
              ),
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
