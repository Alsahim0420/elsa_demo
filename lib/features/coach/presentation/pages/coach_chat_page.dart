import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import 'coach_chat_view.dart';

/// `/coach/conversacion`: la conversación sola, para entrar desde una
/// pantalla fuera del shell (`/sesion`, con la sesión como contexto).
class CoachChatPage extends StatelessWidget {
  const CoachChatPage({super.key, required this.args, this.onToggleTheme});

  final CoachChatArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.elsaColors.bgCanvas,
    body: SafeArea(
      top: false,
      child: CoachChatView(
        agentId: args.agentId,
        origin: args.origin,
        sessionId: args.sessionId,
        onBack: () => Navigator.of(context).maybePop(),
        onToggleTheme: onToggleTheme,
      ),
    ),
  );
}
