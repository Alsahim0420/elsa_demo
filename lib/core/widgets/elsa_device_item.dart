import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_badge.dart';
import 'elsa_button.dart';
import 'elsa_card.dart';
import 'elsa_list.dart';

/// Acción de texto de un [ElsaDeviceItem] («Conectar», «Sincronizar ahora»,
/// «Desconectar», «Reconectar»…). Sin [onPressed] se ve deshabilitada
/// (p. ej. «Sincronizando»).
class ElsaDeviceAction {
  const ElsaDeviceAction({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;
}

/// `Ítem de dispositivo (SD 11.14)`.
///
/// Card con padding 16: `DeviceRow` (logo 48, nombre e interruptor) y, debajo,
/// «Estado y acción»: `Badge` del estado, el [detail] opcional (p. ej.
/// «Última sincronización: hoy, 6:12 a. m.», `caption` `text.secondary`) y
/// los botones `text` de [actions].
class ElsaDeviceItem extends StatelessWidget {
  const ElsaDeviceItem({
    super.key,
    required this.name,
    required this.connected,
    required this.statusLabel,
    required this.status,
    this.onToggle,
    this.logoImage,
    this.detail,
    this.actions = const [],
  });

  final String name;

  /// Posición del interruptor.
  final bool connected;

  /// `null` deshabilita el interruptor.
  final ValueChanged<bool>? onToggle;
  final ImageProvider? logoImage;
  final String statusLabel;
  final ElsaStatus status;
  final String? detail;
  final List<ElsaDeviceAction> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ElsaDeviceRow(
            name: name,
            connected: connected,
            onChanged: onToggle,
            logoImage: logoImage,
          ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaBadge(label: statusLabel, status: status),
          if (detail != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(detail!, style: t.caption.copyWith(color: c.textSecondary)),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: ElsaSpace.space2),
            Wrap(
              spacing: ElsaSpace.space2,
              runSpacing: ElsaSpace.space1,
              children: [
                for (final a in actions)
                  ElsaButton(
                    label: a.label,
                    onPressed: a.onPressed,
                    variant: ElsaButtonVariant.text,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
