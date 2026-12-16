import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/coach_chat/coach_chat_bloc.dart';

/// «¿Borrar el historial del coach?» (COA-008): confirmar y error. Se
/// cierra solo cuando el borrado termina bien.
Future<void> showDeleteHistoryDialog(
  BuildContext context,
  CoachChatBloc bloc,
) async {
  await showElsaDialog<void>(
    context: context,
    builder: (_) =>
        BlocProvider.value(value: bloc, child: const _DeleteHistoryDialog()),
  );
  if (!bloc.isClosed) bloc.add(const CoachDeleteDismissed());
}

class _DeleteHistoryDialog extends StatelessWidget {
  const _DeleteHistoryDialog();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<CoachChatBloc>();
    return BlocConsumer<CoachChatBloc, CoachChatState>(
      listenWhen: (a, b) =>
          a.noticeId != b.noticeId && b.notice == CoachNotice.historyCleared,
      listener: (context, _) => Navigator.of(context).pop(),
      builder: (context, state) {
        final deleting = state.deleteStatus == CoachDeleteStatus.deleting;
        return ElsaDialog(
          title: s.coachDeleteTitle,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.coachDeleteBody, style: context.elsaText.bodySm),
              if (state.deleteStatus == CoachDeleteStatus.failed) ...[
                const SizedBox(height: ElsaSpace.space3),
                ElsaNotice(
                  message: s.coachDeleteFailed,
                  kind: ElsaNoticeKind.danger,
                ),
              ],
            ],
          ),
          primaryLabel: s.coachDeleteConfirm,
          onPrimary: deleting
              ? null
              : () => bloc.add(const CoachHistoryCleared()),
          secondaryLabel: s.cancel,
          onSecondary: () => Navigator.of(context).pop(),
          onClose: () => Navigator.of(context).pop(),
        );
      },
    );
  }
}

/// «Recetas a tu medida» (COA-010): pedir una receta sin Pro. «Quiero ser
/// Pro» abre la compra y, si compra, el chat se desbloquea.
Future<void> showRecipesUpsell(BuildContext context, CoachChatBloc bloc) =>
    showElsaDialog<void>(
      context: context,
      builder: (dialogContext) {
        final s = dialogContext.strings;
        final c = dialogContext.elsaColors;
        final t = dialogContext.elsaText;

        Widget plan(IconData icon, String name, String body) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: ElsaSize.iconLg, color: c.textPrimary),
            const SizedBox(width: ElsaSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: t.titleMd),
                  const SizedBox(height: ElsaSpace.space1),
                  Text(body, style: t.bodySm),
                ],
              ),
            ),
          ],
        );

        return ElsaDialog(
          title: s.coachRecipesTitle,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.coachRecipesBody, style: t.bodySm),
              const SizedBox(height: ElsaSpace.space5),
              plan(ElsaIcons.x, s.coachPlanFree, s.coachRecipesFree),
              const SizedBox(height: ElsaSpace.space4),
              plan(ElsaIcons.check, s.coachPlanPremium, s.coachRecipesPremium),
              const SizedBox(height: ElsaSpace.space5),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ElsaLinkArrow(
                  label: s.seeAllPro,
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    seeAllPro(context, ProFeature.nutritionCoach);
                  },
                ),
              ),
            ],
          ),
          primaryLabel: s.wantPro,
          onPrimary: () async {
            Navigator.of(dialogContext).pop();
            if (await buyPro(context, ProFeature.nutritionCoach) &&
                !bloc.isClosed) {
              bloc.add(const CoachProUnlocked());
            }
          },
          secondaryLabel: s.maybeLater,
          onSecondary: () => Navigator.of(dialogContext).pop(),
          onClose: () => Navigator.of(dialogContext).pop(),
        );
      },
    );
