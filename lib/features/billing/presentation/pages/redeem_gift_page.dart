import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/billing_failure.dart';
import '../bloc/redeem_gift/redeem_gift_bloc.dart';

/// Canjear un código de regalo (PAG-005).
class RedeemGiftPage extends StatelessWidget {
  const RedeemGiftPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<RedeemGiftBloc>(),
    child: const _RedeemGiftView(),
  );
}

class _RedeemGiftView extends StatelessWidget {
  const _RedeemGiftView();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocBuilder<RedeemGiftBloc, RedeemGiftState>(
      builder: (context, state) {
        final bloc = context.read<RedeemGiftBloc>();
        final until = state.until;
        final error = switch (state.failure) {
          null => null,
          BillingFailureType.giftUsed => s.giftUsed,
          BillingFailureType.offline => s.proOffline,
          BillingFailureType.giftInvalid ||
          BillingFailureType.invalidCode => s.giftInvalid,
          _ => s.proSaveFailed,
        };
        return ElsaPageScaffold(
          title: s.giftTitle,
          actions: [
            if (until == null)
              ElsaButton(
                label: s.giftRedeem,
                expand: true,
                loading: state.busy,
                onPressed: state.code.trim().isEmpty || state.busy
                    ? null
                    : () => bloc.add(const RedeemGiftSubmitted()),
              )
            else
              ElsaButton(
                label: s.understood,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (until != null)
                ElsaNotice(
                  message: s.giftDone(until),
                  kind: ElsaNoticeKind.success,
                )
              else
                ElsaTextField(
                  label: s.giftCode,
                  enabled: !state.busy,
                  errorText: error,
                  textInputAction: TextInputAction.done,
                  onChanged: (v) => bloc.add(RedeemGiftCodeChanged(v)),
                  onSubmitted: (_) => bloc.add(const RedeemGiftSubmitted()),
                ),
              const SizedBox(height: ElsaSpace.space4),
            ],
          ),
        );
      },
    );
  }
}
