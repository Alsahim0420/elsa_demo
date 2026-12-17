import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/club_balance/club_balance_bloc.dart';

/// Club ELSA en Mi Perfil (CLB-011 · Perfil sin tienda activa): nivel,
/// saldo y avance. Necesita el `ClubBalanceBloc` arriba (lo da el shell).
/// Sin saldo aún, no se ve.
class ClubElsaSummaryCard extends StatelessWidget {
  const ClubElsaSummaryCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final state = context.watch<ClubBalanceBloc>().state;
    final balance = state.balance;
    if (balance == null || balance.isEmpty) return const SizedBox.shrink();
    final line = s.clubElsaSummaryLine(state.level.number, balance.spendable);
    return ElsaCard(
      onTap: onOpen,
      semanticLabel: s.clubElsaTitle,
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  ElsaIcons.medal,
                  size: ElsaSize.iconLg,
                  color: c.textBrand,
                ),
                const SizedBox(width: ElsaSpace.space2),
                Expanded(child: Text(s.clubElsaTitle, style: t.titleMd)),
                Text(
                  s.clubElsaSeeClub,
                  style: t.bodySmMedium.copyWith(color: c.textBrand),
                ),
              ],
            ),
            const SizedBox(height: ElsaSpace.space2),
            Text(line, style: t.bodySm),
            const SizedBox(height: ElsaSpace.space2),
            ElsaProgressBar(value: state.progress.fraction),
            if (!balance.storeEnabled) ...[
              const SizedBox(height: ElsaSpace.space3),
              ElsaNotice(
                message:
                    '${s.clubElsaStoreSoon}. ${s.clubElsaStoreSoonMessage}',
                kind: ElsaNoticeKind.comingSoon,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
