import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/session.dart';
import '../bloc/week_sessions/week_sessions_bloc.dart';
import '../pages/goal_gate_sheet.dart';
import 'goals_texts.dart';

/// Entrada provisional a «03 · Objetivos y plan» en la pestaña Entreno de
/// Inicio (propuesta: Penpot no define todavía desde dónde se abre).
class TrainingEntryCard extends StatelessWidget {
  const TrainingEntryCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<WeekSessionsBloc>()..add(const WeekSessionsRequested()),
    child: const _TrainingEntryView(),
  );
}

class _TrainingEntryView extends StatelessWidget {
  const _TrainingEntryView();

  Future<void> _openSession(BuildContext context, String id) async {
    final bloc = context.read<WeekSessionsBloc>();
    await Navigator.of(context)
        .pushNamed(AppRoutes.session, arguments: SessionArgs(id));
    bloc.add(const WeekSessionsRequested());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<WeekSessionsBloc>().state;
    final today = DateUtils.dateOnly(DateTime.now());
    final todaySession = state.sessions
        .where((x) => DateUtils.isSameDay(x.date, today))
        .firstOrNull;
    final days = s.weekdayShort;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaListGroup(
          title: s.trainingCardTitle,
          rows: [
            ElsaListRow(
              label: s.findGoal,
              value: '',
              onTap: () => showGoalGate(context),
            ),
            ElsaListRow(
              label: s.racePlanTitle,
              value: '',
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.racePlanEntry),
            ),
            if (todaySession != null)
              ElsaListRow(
                label: s.todaySession,
                value: s.sessionStatusLabel(todaySession.status),
                onTap: () => _openSession(context, todaySession.id),
              ),
          ],
        ),
        if (state.status == WeekSessionsStatus.ready &&
            state.sessions.isNotEmpty) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            title: s.thisWeek,
            rows: [
              for (final PlannedSession x in state.sessions)
                ElsaListRow(
                  label: s.sessionRow(
                    days[x.date.weekday - 1],
                    s.sessionTitleOf(x),
                  ),
                  value: s.sessionStatusLabel(x.status),
                  onTap: () => _openSession(context, x.id),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
