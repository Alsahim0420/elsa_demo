import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/club_balance/club_balance_bloc.dart';

/// Avisa dentro de la app cuando se sube de nivel en el Club (propuesto).
/// El aviso push «Nuevo nivel» lo manda el backend (notificaciones).
class ClubElsaListener extends StatelessWidget {
  const ClubElsaListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<ClubBalanceBloc, ClubBalanceState>(
        listenWhen: (a, b) => a.levelUpId != b.levelUpId,
        listener: (context, state) => showElsaToast(
          context,
          message: context.strings.clubElsaLevelUp(state.level.number),
          status: ElsaStatus.success,
        ),
        child: child,
      );
}
