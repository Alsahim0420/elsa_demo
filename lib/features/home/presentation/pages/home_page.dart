import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/bloc/auth/auth_bloc.dart';
import '../../../goals/presentation/widgets/training_entry_card.dart';
import '../../../onboarding/presentation/bloc/getting_started/getting_started_bloc.dart';
import '../../../onboarding/presentation/widgets/getting_started_section.dart';

/// Inicio provisional: lo que muestra «Entrada · Éxito» (saludo y tarjetas
/// cargando) con la tarjeta «Primeros pasos». La página «04 · Inicio» se
/// implementa aparte. La pestaña Perfil muestra la entrada «Primeros pasos»
/// si se cerró la tarjeta (ONB-016). La pestaña Entreno lleva la entrada
/// provisional a objetivos, plan de carrera y sesiones.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<GettingStartedBloc>()..add(const GettingStartedStarted()),
    child: _HomeView(onToggleTheme: onToggleTheme),
  );
}

class _HomeView extends StatefulWidget {
  const _HomeView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  static const _trainingTab = 1;
  static const _profileTab = 4;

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
      body: _tab == _profileTab
          ? _ProfileTab(onReopened: () => setState(() => _tab = 0))
          : ListView(
              padding: const EdgeInsets.all(ElsaSpace.space4),
              children: [
                Text(
                  s.homeDate(now),
                  style: t.captionBold.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: ElsaSpace.space4),
                Text(
                  s.homeGreeting(user?.firstName ?? '', now),
                  style: t.displayMd,
                ),
                const SizedBox(height: ElsaSpace.space6),
                if (_tab == 0) const _GettingStarted(),
                if (_tab == _trainingTab) ...[
                  const TrainingEntryCard(),
                  const SizedBox(height: ElsaSpace.space6),
                ],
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

/// Tarjeta «Primeros pasos» con su separación (nada si está oculta).
class _GettingStarted extends StatelessWidget {
  const _GettingStarted();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GettingStartedBloc>().state;
    if (!state.ready || state.hidden || state.allDone) {
      return const SizedBox.shrink();
    }
    return const Padding(
      padding: EdgeInsets.only(bottom: ElsaSpace.space4),
      child: GettingStartedSection(),
    );
  }
}

/// Mi Perfil provisional (ONB-016): esqueletos con la entrada «Primeros
/// pasos» si la tarjeta se cerró.
class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.onReopened});

  final VoidCallback onReopened;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GettingStartedBloc>().state;
    final showEntry = state.ready && state.hidden && !state.allDone;
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space2,
      ),
      children: [
        const ElsaSkeleton(height: 160, borderRadius: ElsaRadius.mdAll),
        const SizedBox(height: ElsaSpace.space4),
        const ElsaSkeleton(height: 64, borderRadius: ElsaRadius.mdAll),
        const SizedBox(height: ElsaSpace.space4),
        if (showEntry) ...[
          GettingStartedProfileEntry(onReopened: onReopened),
          const SizedBox(height: ElsaSpace.space4),
        ],
        const ElsaSkeleton(height: 200, borderRadius: ElsaRadius.mdAll),
      ],
    );
  }
}
