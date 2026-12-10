import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/bloc/auth/auth_bloc.dart';
import '../../../goals/presentation/pages/goal_gate_sheet.dart';
import '../../../onboarding/presentation/bloc/getting_started/getting_started_bloc.dart';
import '../../../onboarding/presentation/widgets/getting_started_section.dart';
import '../bloc/home/home_bloc.dart';
import '../bloc/home_feed/home_feed_bloc.dart';
import '../widgets/home_cards.dart';
import '../widgets/home_feed_section.dart';

/// Pestaña Inicio (INI-002): fecha y saludo, «Primeros pasos», cuenta
/// regresiva, hoy, evento, coach y feed. Se refresca deslizando hacia abajo.
class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.onOpenTab});

  final ValueChanged<HomeTab> onOpenTab;

  static void reload(BuildContext context) {
    context.read<HomeBloc>().add(const HomeRefreshed());
    context.read<HomeFeedBloc>().add(const HomeFeedRefreshed());
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<HomeBloc>();
    reload(context);
    await bloc.stream.firstWhere((s) => !s.refreshing);
  }

  /// Abre [route] y al volver recarga Inicio (pudo cambiar el plan o la
  /// sesión).
  Future<void> _push(BuildContext context, String route, [Object? args]) async {
    await Navigator.of(context).pushNamed(route, arguments: args);
    if (context.mounted) reload(context);
  }

  Future<void> _defineGoal(BuildContext context) async {
    await showGoalGate(context);
    if (context.mounted) reload(context);
  }

  void _soon(BuildContext context) => showElsaToast(
    context,
    message: context.strings.comingSoon,
    status: ElsaStatus.info,
  );

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final state = context.watch<HomeBloc>().state;
    final firstName = context.select(
      (AuthBloc b) => b.state.user?.firstName ?? '',
    );
    final current = DateTime.now();
    final today = DateTime(current.year, current.month, current.day);

    final cards = <Widget>[];
    if (state.contentLoading) {
      for (var i = 0; i < 4; i++) {
        if (i == 2 && state.showTrouble) cards.add(const HomeTroubleNotice());
        cards.add(const ElsaSkeletonListItem());
      }
    } else {
      final training = state.training;
      final highlights = state.highlights;
      final event = highlights?.event;
      if (state.showTrouble) cards.add(const HomeTroubleNotice());
      if (event != null && event.inRaceWindow) {
        cards.add(
          RaceWindowCard(
            event: event,
            today: today,
            onWantPlan: () => _push(context, AppRoutes.racePlanEntry),
          ),
        );
      }
      switch (state.trainingStatus) {
        case HomeSectionStatus.loading:
          cards.add(const ElsaSkeletonListItem());
        case HomeSectionStatus.failure:
          break;
        case HomeSectionStatus.ready:
          final goal = training!.activeGoal;
          final session = training.todaySession;
          if (goal == null) {
            cards.add(DefineGoalCard(onDefine: () => _defineGoal(context)));
          } else {
            cards.add(CountdownCard(goal: goal, today: today));
            cards.add(
              session == null
                  ? RestDayCard(onSeePlan: () => onOpenTab(HomeTab.training))
                  : TodayCard(
                      session: session,
                      weekProgress: training.weekProgress,
                      onStart: () => _push(
                        context,
                        AppRoutes.session,
                        SessionArgs(session.id),
                      ),
                    ),
            );
          }
      }
      switch (state.highlightsStatus) {
        case HomeSectionStatus.loading:
          cards.add(const ElsaSkeletonListItem());
        case HomeSectionStatus.failure:
          break;
        case HomeSectionStatus.ready:
          if (event != null && !event.inRaceWindow) {
            cards.add(
              ElsaMediaRow(
                title: event.name,
                body: s.homeEventBody(event.daysUntil(today)),
                onTap: () => _soon(context),
              ),
            );
          }
          cards.add(
            CoachCard(
              message: highlights!.coachMessage,
              onTalk: () => onOpenTab(HomeTab.coach),
            ),
          );
      }
      cards.add(
        HomeFeedSection(
          onOpenSession: (id) =>
              _push(context, AppRoutes.session, SessionArgs(id)),
        ),
      );
    }

    return ElsaRefresh(
      onRefresh: () => _refresh(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(ElsaSpace.space4),
        children: [
          Text(
            s.homeDate(current).toUpperCase(),
            style: t.captionBold.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space4),
          Semantics(
            header: true,
            child: Text(s.homeGreeting(firstName, current), style: t.displayMd),
          ),
          const SizedBox(height: ElsaSpace.space6),
          if (!state.contentLoading) const _GettingStarted(),
          for (final card in cards) ...[
            card,
            const SizedBox(height: ElsaSpace.space4),
          ],
        ],
      ),
    );
  }
}

/// Tarjeta «Primeros pasos» con su separación (nada si está oculta o
/// completa).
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
