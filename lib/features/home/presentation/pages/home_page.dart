import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/bloc/auth/auth_bloc.dart';

/// Inicio provisional: lo que muestra «Entrada · Éxito» (saludo y tarjetas
/// cargando). La página «04 · Inicio» se implementa aparte.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  Future<void> _confirmSignOut() {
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
    final t = context.elsaText;
    final c = context.elsaColors;
    final user = context.select((AuthBloc b) => b.state.user);
    final name = user?.name ?? '';
    final now = DateTime.now();

    final destinations = [
      ElsaNavDestination(label: s.navHome, icon: ElsaIcons.house),
      ElsaNavDestination(label: s.navTraining, icon: ElsaIcons.bicycle),
      ElsaNavDestination(label: s.navCoach, icon: ElsaIcons.chatCircleDots),
      ElsaNavDestination(label: s.navCommunity, icon: ElsaIcons.usersThree),
      ElsaNavDestination(
        label: s.navProfile,
        iconBuilder: (_, _) => ElsaAvatar(name: name),
      ),
    ];

    return Scaffold(
      backgroundColor: c.bgCanvas,
      appBar: ElsaAppBar(
        leading: const ElsaLogo(),
        center: const SizedBox.shrink(),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.onToggleTheme != null)
              ElsaThemeToggle(onPressed: widget.onToggleTheme!),
            const SizedBox(width: ElsaSpace.space2),
            ElsaPressable(
              onTap: _confirmSignOut,
              semanticLabel: s.signOutTitle,
              borderRadius: ElsaRadius.fullAll,
              builder: (_, _) => SizedBox.square(
                dimension: ElsaSize.touch,
                child: Center(child: ElsaAvatar(name: name)),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(ElsaSpace.space4),
        children: [
          Text(
            s.homeDate(now),
            style: t.captionBold.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space4),
          Text(s.homeGreeting(user?.firstName ?? '', now), style: t.displayMd),
          const SizedBox(height: ElsaSpace.space6),
          for (var i = 0; i < 4; i++) ...[
            const ElsaSkeletonListItem(),
            const SizedBox(height: ElsaSpace.space4),
          ],
        ],
      ),
      bottomNavigationBar: ElsaBottomNav(
        destinations: destinations,
        selectedIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
      ),
    );
  }
}
