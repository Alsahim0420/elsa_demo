import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Hoja Premium («Mueve tus entrenos»). Devuelve `true` con «Quiero ser
/// Premium»; «Quizás luego» o la X la cierran sin nada.
Future<bool> showPremiumSheet(BuildContext context) async {
  final wants = await showElsaModal<bool>(
    context: context,
    builder: (_) => const PremiumSheet(),
  );
  return wants ?? false;
}

class PremiumSheet extends StatelessWidget {
  const PremiumSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    return ElsaModal(
      title: s.premiumTitle,
      closeLabel: s.close,
      onClose: () => nav.pop(false),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElsaBadge(label: s.badgePremium, status: ElsaStatus.success),
          const SizedBox(height: ElsaSpace.space3),
          Text(
            s.premiumMessage,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            rows: [
              ElsaListRow(label: s.tierFree, value: s.tierFreeBody),
              ElsaListRow(label: s.tierPremium, value: s.tierPremiumBody),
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
