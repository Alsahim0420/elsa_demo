import 'package:material_ui/material_ui.dart';

import '../../domain/entities/coach_agent.dart';
import 'coach_chat_view.dart';
import 'coach_team_view.dart';

/// Pestaña Coach del shell: «Tu equipo» o, con [agentId], la conversación
/// (con la navegación inferior visible, como en Penpot). No se construye
/// hasta abrirla por primera vez ([active]).
class CoachTab extends StatefulWidget {
  const CoachTab({
    super.key,
    required this.active,
    required this.agentId,
    required this.origin,
    required this.onOpenAgent,
    required this.onClose,
    this.onToggleTheme,
  });

  final bool active;
  final String? agentId;
  final CoachOrigin origin;
  final ValueChanged<String> onOpenAgent;

  /// Vuelve de la conversación a «Tu equipo».
  final VoidCallback onClose;
  final VoidCallback? onToggleTheme;

  @override
  State<CoachTab> createState() => _CoachTabState();
}

class _CoachTabState extends State<CoachTab> {
  late bool _visited = widget.active;

  @override
  void didUpdateWidget(CoachTab old) {
    super.didUpdateWidget(old);
    if (widget.active) _visited = true;
  }

  @override
  Widget build(BuildContext context) {
    if (!_visited) return const SizedBox.shrink();
    final agentId = widget.agentId;
    if (agentId == null) {
      return CoachTeamView(onOpenAgent: widget.onOpenAgent);
    }
    return CoachChatView(
      key: ValueKey('$agentId-${widget.origin.name}'),
      agentId: agentId,
      origin: widget.origin,
      onBack: widget.onClose,
      onToggleTheme: widget.onToggleTheme,
    );
  }
}
