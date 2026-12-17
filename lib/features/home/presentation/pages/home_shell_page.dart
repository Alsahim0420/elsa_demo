import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../billing/presentation/bloc/entitlements/entitlements_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../challenges/presentation/bloc/challenge_actions/challenge_actions_bloc.dart';
import '../../../challenges/presentation/bloc/challenge_list/challenge_list_bloc.dart';
import '../../../challenges/presentation/bloc/challenge_progress/challenge_progress_bloc.dart';
import '../../../challenges/presentation/widgets/challenge_actions.dart';
import '../../../clubs/presentation/bloc/club_actions/club_actions_bloc.dart';
import '../../../clubs/presentation/bloc/my_clubs/my_clubs_bloc.dart';
import '../../../clubs/presentation/widgets/club_actions.dart';
import '../../../club_elsa/presentation/bloc/club_balance/club_balance_bloc.dart';
import '../../../club_elsa/presentation/pages/club_elsa_tab.dart';
import '../../../club_elsa/presentation/widgets/club_elsa_listener.dart';
import '../../../coach/domain/entities/coach_agent.dart';
import '../../../events/presentation/bloc/event_actions/event_actions_bloc.dart';
import '../../../events/presentation/bloc/events/events_bloc.dart';
import '../../../events/presentation/widgets/event_actions.dart';
import '../../../coach/presentation/pages/coach_tab.dart';
import '../../../notifications/presentation/bloc/notifications/notifications_bloc.dart';
import '../../../notifications/presentation/widgets/notifications_listener.dart';
import '../../../onboarding/presentation/bloc/getting_started/getting_started_bloc.dart';
import '../../../profile/presentation/bloc/profile/profile_bloc.dart';
import '../../../profile/presentation/pages/profile_tab.dart';
import '../../../profile/presentation/widgets/person_name.dart';
import '../../../social/presentation/bloc/post_actions/post_actions_bloc.dart';
import '../../../social/presentation/bloc/post_list/post_list_bloc.dart';
import '../../../social/presentation/widgets/social_dialogs.dart';
import '../../../training/presentation/pages/training_tab.dart';
import '../bloc/home/home_bloc.dart';
import '../widgets/home_top_bar.dart';
import 'community_tab.dart';
import 'home_view.dart';

/// Contenedor de la app con sesión (`/inicio`): barra superior, las seis
/// pestañas de la navegación inferior (SD 11.9 y CLB-020) y su contenido. Cada
/// pestaña conserva su estado al cambiar; las pantallas de detalle se abren
/// encima con el `Navigator` principal.
class HomeShellPage extends StatelessWidget {
  const HomeShellPage({
    super.key,
    this.args = const HomeArgs(),
    this.onToggleTheme,
  });

  final HomeArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => sl<HomeBloc>()..add(const HomeStarted())),
      BlocProvider(
        create: (_) => sl<SocialFeedBloc>()..add(const PostListStarted()),
      ),
      BlocProvider(
        create: (_) => sl<MyFeedBloc>()..add(const PostListStarted()),
      ),
      // Único para toda la app: ver [PostActionsListener].
      BlocProvider.value(value: sl<PostActionsBloc>()),
      // La misma lista en Inicio, Comunidad y Mi Perfil.
      BlocProvider(
        create: (_) => sl<MyClubsBloc>()..add(const MyClubsStarted()),
      ),
      BlocProvider.value(value: sl<ClubActionsBloc>()),
      BlocProvider.value(value: sl<ChallengeActionsBloc>()),
      // Suma a los retos cada actividad y sesión, esté donde esté la persona.
      BlocProvider.value(value: sl<ChallengeProgressBloc>()),
      // Se carga al abrir Comunidad · Retos por primera vez.
      BlocProvider(
        create: (_) =>
            sl<ChallengeListBloc>()..add(const ChallengeListStarted()),
      ),
      // Se carga al abrir Comunidad · Eventos por primera vez.
      BlocProvider(create: (_) => sl<EventsBloc>()..add(const EventsStarted())),
      // Único para toda la app: ver [EventActionsListener].
      BlocProvider.value(value: sl<EventActionsBloc>()),
      BlocProvider(
        create: (_) =>
            sl<GettingStartedBloc>()..add(const GettingStartedStarted()),
      ),
      BlocProvider(
        create: (_) => sl<ProfileBloc>()..add(const ProfileStarted()),
      ),
      // Único para toda la app: saldo y nivel del Club ELSA.
      BlocProvider.value(value: sl<ClubBalanceBloc>()),
    ],
    child: PostActionsListener(
      child: ClubActionsListener(
        child: ChallengeActionsListener(
          child: EventActionsListener(
            child: NotificationsListener(
              child: ClubElsaListener(
                child: _HomeShell(
                  initialTab: args.tab,
                  initialSection: args.trainingSection,
                  initialCommunity: args.communitySection,
                  onToggleTheme: onToggleTheme,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _HomeShell extends StatefulWidget {
  const _HomeShell({
    required this.initialTab,
    required this.initialSection,
    required this.initialCommunity,
    this.onToggleTheme,
  });

  final HomeTab initialTab;
  final TrainingSection initialSection;
  final CommunitySection initialCommunity;
  final VoidCallback? onToggleTheme;

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  late HomeTab _tab = widget.initialTab;
  late TrainingSection _section = widget.initialSection;
  late CommunitySection _community = widget.initialCommunity;

  /// Conversación abierta en la pestaña Coach (`null`: «Tu equipo»).
  String? _coachAgent;
  CoachOrigin _coachOrigin = CoachOrigin.tab;

  bool get _inCoachChat => _tab == HomeTab.coach && _coachAgent != null;

  @override
  void initState() {
    super.initState();
    // Con sesión: contador, permiso y recordatorios (el bloc es global).
    context.read<NotificationsBloc>().add(const NotificationsStarted());
    context.read<EntitlementsBloc>().add(const EntitlementsStarted());
    context.read<ClubBalanceBloc>().add(const ClubBalanceStarted());
  }

  /// Navegación inferior.
  void _select(HomeTab tab) => setState(() => _tab = tab);

  /// Desde Inicio o Entreno: abrir Coach es «Hablar con coach», que entra
  /// directo a la conversación con el coach.
  void _open(HomeTab tab) => setState(() {
    if (tab == HomeTab.coach) {
      _coachOrigin = _tab == HomeTab.home
          ? CoachOrigin.home
          : CoachOrigin.training;
      _coachAgent = CoachAgent.coachId;
    }
    _tab = tab;
  });

  /// Desde Inicio: «Ver todos los clubes» o «Ver todos los retos».
  void _openCommunity(CommunitySection section) => setState(() {
    _tab = HomeTab.community;
    _community = section;
  });

  void _openAgent(String id) => setState(() {
    _coachOrigin = CoachOrigin.tab;
    _coachAgent = id;
  });

  void _closeCoachChat() => setState(() => _coachAgent = null);

  /// Calendario de la barra superior: Entreno · Semana.
  void _openCalendar() => setState(() {
    _tab = HomeTab.training;
    _section = TrainingSection.week;
  });

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final name = watchPersonName(context);

    // Con el teclado abierto se oculta la navegación inferior (propuesto)
    // para que el campo del chat quede justo sobre el teclado.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: !_inCoachChat,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _inCoachChat) _closeCoachChat();
      },
      child: Scaffold(
        backgroundColor: context.elsaColors.bgCanvas,
        // La conversación del coach trae su propia barra (COA-004).
        appBar: _inCoachChat
            ? null
            : HomeTopBar(
                onOpenTab: _open,
                onOpenCalendar: _openCalendar,
                onToggleTheme: widget.onToggleTheme,
              ),
        body: IndexedStack(
          index: _tab.index,
          children: [
            HomeView(onOpenTab: _open, onOpenCommunity: _openCommunity),
            TrainingTab(
              section: _section,
              onSectionChanged: (x) => setState(() => _section = x),
              onOpenTab: _open,
            ),
            CoachTab(
              active: _tab == HomeTab.coach,
              agentId: _coachAgent,
              origin: _coachOrigin,
              onOpenAgent: _openAgent,
              onClose: _closeCoachChat,
              onToggleTheme: widget.onToggleTheme,
            ),
            CommunityTab(
              section: _community,
              onSectionChanged: (x) => setState(() => _community = x),
            ),
            ClubElsaTab(
              onSeeChallenges: () =>
                  _openCommunity(CommunitySection.challenges),
            ),
            ProfileTab(
              onReopened: () => _open(HomeTab.home),
              onOpenClub: () => _select(HomeTab.club),
            ),
          ],
        ),
        bottomNavigationBar: keyboard
            ? null
            : ElsaBottomNav(
                destinations: [
                  ElsaNavDestination(label: s.navHome, icon: ElsaIcons.house),
                  ElsaNavDestination(
                    label: s.navTraining,
                    icon: ElsaIcons.bicycle,
                  ),
                  ElsaNavDestination(
                    label: s.navCoach,
                    icon: ElsaIcons.chatCircleDots,
                  ),
                  ElsaNavDestination(
                    label: s.navCommunity,
                    icon: ElsaIcons.usersThree,
                  ),
                  ElsaNavDestination(label: s.navClub, icon: ElsaIcons.medal),
                  ElsaNavDestination(
                    label: s.navProfile,
                    iconBuilder: (_, _) => ElsaAvatar(name: name),
                  ),
                ],
                selectedIndex: _tab.index,
                onSelected: (i) => _select(HomeTab.values[i]),
              ),
      ),
    );
  }
}
