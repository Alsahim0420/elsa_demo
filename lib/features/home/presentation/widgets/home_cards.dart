import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/presentation/widgets/goals_texts.dart';
import '../../domain/entities/home_highlights.dart';

/// Sobrelínea de las tarjetas de Inicio (`label.caps`, `text.secondary`).
class HomeOverline extends StatelessWidget {
  const HomeOverline(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text.toUpperCase(),
      style: context.elsaText.labelCaps.copyWith(
        color: context.elsaColors.textSecondary,
      ),
    ),
  );
}

/// Tarjeta de Inicio: card `bg.surface` con padding 16 y columna con
/// separación 8; la acción (si hay) va 16 más abajo.
class _HomeCard extends StatelessWidget {
  const _HomeCard({required this.children, this.action});

  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) => ElsaCard(
    padding: const EdgeInsets.all(ElsaSpace.space4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in children) ...[
          if (c != children.first) const SizedBox(height: ElsaSpace.space2),
          c,
        ],
        if (action != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          action!,
        ],
      ],
    ),
  );
}

Text _title(BuildContext context, String text) =>
    Text(text, style: context.elsaText.titleMd);

Text _secondary(BuildContext context, String text) => Text(
  text,
  style: context.elsaText.bodyMd.copyWith(
    color: context.elsaColors.textSecondary,
  ),
);

ElsaButton _action(String label, VoidCallback? onPressed) => ElsaButton(
  label: label,
  onPressed: onPressed,
  variant: ElsaButtonVariant.outlineBrand,
  expand: true,
);

/// «Cuenta regresiva»: objetivo, semanas que faltan, fecha y avance.
class CountdownCard extends StatelessWidget {
  const CountdownCard({super.key, required this.goal, required this.today});

  final ActiveGoal goal;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return _HomeCard(
      children: [
        HomeOverline(s.homeCountdownOverline),
        _title(context, goal.goal.name),
        _secondary(
          context,
          s.homeCountdown(goal.weeksLeft(today), goal.goal.date),
        ),
        const SizedBox(height: ElsaSpace.space1),
        ElsaProgressBar(value: goal.progress(today), label: s.homeProgress),
      ],
    );
  }
}

/// «Hoy · entreno»: avance de la semana, la sesión y «Empezar sesión».
class TodayCard extends StatelessWidget {
  const TodayCard({
    super.key,
    required this.session,
    required this.weekProgress,
    required this.onStart,
  });

  final PlannedSession session;
  final double weekProgress;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return _HomeCard(
      action: _action(s.homeStartSession, onStart),
      children: [
        HomeOverline(s.homeTodayOverline),
        _secondary(context, s.homeWeekProgress(weekProgress)),
        _title(context, s.sessionTitleOf(session)),
      ],
    );
  }
}

/// «Día de descanso» con «Ver mi plan».
class RestDayCard extends StatelessWidget {
  const RestDayCard({super.key, required this.onSeePlan});

  final VoidCallback onSeePlan;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return _HomeCard(
      action: _action(s.homeSeePlan, onSeePlan),
      children: [
        _title(context, s.homeRestTitle),
        _secondary(context, s.homeRestBody),
      ],
    );
  }
}

/// Cuenta nueva: «Tu objetivo · Define tu meta de la temporada».
class DefineGoalCard extends StatelessWidget {
  const DefineGoalCard({super.key, required this.onDefine});

  final VoidCallback onDefine;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return _HomeCard(
      action: _action(s.homeDefineGoal, onDefine),
      children: [
        HomeOverline(s.homeGoalOverline),
        _title(context, s.homeGoalTitle),
        _secondary(context, s.homeGoalBody),
      ],
    );
  }
}

/// Evento con la carrera en la ventana del plan: «Quiero mi plan de
/// carrera».
class RaceWindowCard extends StatelessWidget {
  const RaceWindowCard({
    super.key,
    required this.event,
    required this.today,
    required this.onWantPlan,
  });

  final CommunityEvent event;
  final DateTime today;
  final VoidCallback onWantPlan;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return _HomeCard(
      action: _action(s.homeWantRacePlan, onWantPlan),
      children: [
        HomeOverline(s.homeEventOverline),
        _title(context, event.name),
        _secondary(context, s.homeEventIn(event.daysUntil(today))),
      ],
    );
  }
}

/// «Tu coach dice» con «Hablar con coach →».
class CoachCard extends StatelessWidget {
  const CoachCard({super.key, required this.message, required this.onTalk});

  final String message;
  final VoidCallback onTalk;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return _HomeCard(
      children: [
        HomeOverline(s.homeCoachOverline),
        Text(message, style: context.elsaText.bodyMd),
        Align(
          alignment: Alignment.centerLeft,
          child: ElsaLinkArrow(label: s.homeTalkToCoach, onPressed: onTalk),
        ),
      ],
    );
  }
}

/// «¿Problemas al cargar? Desliza para refrescar.».
class HomeTroubleNotice extends StatelessWidget {
  const HomeTroubleNotice({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space1),
    child: Text(
      context.strings.homeTrouble,
      textAlign: TextAlign.center,
      style: context.elsaText.bodyMd.copyWith(
        color: context.elsaColors.textSecondary,
      ),
    ),
  );
}
