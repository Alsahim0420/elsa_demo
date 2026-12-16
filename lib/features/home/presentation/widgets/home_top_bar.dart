import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/bloc/auth/auth_bloc.dart';
import '../../../profile/presentation/widgets/person_name.dart';
import '../../../goals/presentation/widgets/premium_sheet.dart';
import '../../../notifications/presentation/bloc/notifications/notifications_bloc.dart';
import '../../../notifications/presentation/widgets/notifications_sheet.dart';
import '../../domain/entities/home_header.dart';
import '../bloc/home/home_bloc.dart';
import 'home_texts.dart';

enum _AccountAction { profile, settings, signOut }

/// Barra superior de la app (SD 11.7) en Inicio: chip del plan, tema,
/// campana, calendario y avatar con su menú (INI-004).
class HomeTopBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeTopBar({
    super.key,
    required this.onOpenTab,
    required this.onOpenCalendar,
    this.onToggleTheme,
  });

  final ValueChanged<HomeTab> onOpenTab;

  /// Abre Entreno · Semana.
  final VoidCallback onOpenCalendar;
  final VoidCallback? onToggleTheme;

  @override
  Size get preferredSize => const Size.fromHeight(ElsaSize.appBar);

  void _soon(BuildContext context) => showElsaToast(
    context,
    message: context.strings.comingSoon,
    status: ElsaStatus.info,
  );

  Future<void> _onPlan(BuildContext context, PlanBadge plan) async {
    if (!plan.isFree) return _soon(context);
    final bloc = context.read<HomeBloc>();
    if (await showPremiumSheet(context)) {
      bloc.add(const HomePremiumRequested());
    }
  }

  Future<void> _openMenu(BuildContext context, BuildContext anchor) async {
    final s = context.strings;
    final action = await showElsaContextMenu<_AccountAction>(
      context: context,
      anchor: anchor,
      items: [
        ElsaContextMenuItem(
          value: _AccountAction.profile,
          label: s.menuMyProfile,
        ),
        ElsaContextMenuItem(
          value: _AccountAction.settings,
          label: s.menuSettings,
        ),
        ElsaContextMenuItem(
          value: _AccountAction.signOut,
          label: s.menuSignOut,
        ),
      ],
    );
    if (!context.mounted) return;
    switch (action) {
      case _AccountAction.profile:
        onOpenTab(HomeTab.profile);
      case _AccountAction.settings:
        _soon(context);
      case _AccountAction.signOut:
        await _confirmSignOut(context);
      case null:
        break;
    }
  }

  /// Confirma y cierra sesión con el caso de uso de auth: la redirección
  /// lleva a Entrada.
  Future<void> _confirmSignOut(BuildContext context) {
    final s = context.strings;
    final auth = context.read<AuthBloc>();
    return showElsaDialog<void>(
      context: context,
      builder: (dialogContext) => ElsaDialog(
        title: s.signOutTitle,
        message: s.signOutMessage,
        primaryLabel: s.signOutConfirm,
        onPrimary: () {
          Navigator.of(dialogContext).pop();
          auth.add(const AuthSignOutRequested());
        },
        secondaryLabel: s.cancel,
        onSecondary: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final header = context.select((HomeBloc b) => b.state.header);
    final name = watchPersonName(context);
    // Una sola fuente: el contador de notificaciones (NOT-005).
    final unread = context.select((NotificationsBloc b) => b.state.unread);

    return ElsaAppTopBar(
      actions: [
        if (header != null) ...[
          Flexible(
            child: ElsaPlanChip(
              label: s.planBadgeLabel(header.plan),
              onPressed: () => _onPlan(context, header.plan),
            ),
          ),
          const SizedBox(width: ElsaSpace.space1_5),
        ],
        if (onToggleTheme != null) ElsaThemeToggle(onPressed: onToggleTheme!),
        ElsaNotificationBell(
          count: unread,
          semanticLabel: s.homeNotifications(unread),
          onPressed: () => showNotificationsSheet(context),
        ),
        ElsaIconButton(
          icon: ElsaIcons.calendarDots,
          semanticLabel: s.homeCalendar,
          onPressed: onOpenCalendar,
        ),
        Builder(
          builder: (anchor) => ElsaPressable(
            onTap: () => _openMenu(context, anchor),
            semanticLabel: s.homeAccountMenu,
            borderRadius: ElsaRadius.fullAll,
            builder: (_, _) => SizedBox.square(
              dimension: ElsaSize.touch,
              child: Center(child: ElsaAvatar(name: name)),
            ),
          ),
        ),
      ],
    );
  }
}
