import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/presentation/widgets/goals_texts.dart';
import '../../../goals/presentation/widgets/training_entry_card.dart';
import '../../domain/entities/load_week.dart';
import '../../domain/entities/performance.dart';
import '../../domain/entities/training_overview.dart';
import '../bloc/training_today/training_today_bloc.dart';
import 'training_card.dart';
import 'training_texts.dart';

/// Lo que Hoy abre fuera de la vista.
class TrainingActions {
  const TrainingActions({
    required this.openSession,
    required this.openCoach,
    required this.connectDevice,
    required this.wantPlan,
    required this.generatePlan,
    required this.shareLocation,
  });

  final ValueChanged<String> openSession;
  final VoidCallback openCoach;
  final VoidCallback connectDevice;

  /// «Quiero mi plan de entrenamiento» (Premium).
  final VoidCallback wantPlan;

  /// «Generar mi plan» (elegir objetivo).
  final VoidCallback generatePlan;

  /// «Compartir mi ubicación» antes de salir (propuesto).
  final VoidCallback shareLocation;
}

/// Entreno · Hoy (ENT-006…010).
class TrainingTodayView extends StatelessWidget {
  const TrainingTodayView({super.key, required this.actions});

  final TrainingActions actions;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<TrainingTodayBloc>().state;
    final overview = state.overview;
    return BlocListener<TrainingTodayBloc, TrainingTodayState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, state) => showElsaToast(
        context,
        message: state.notice == TodayNotice.recoverySaved
            ? s.recoverySaved
            : s.recoverySaveFailed,
        status: state.notice == TodayNotice.recoverySaved
            ? ElsaStatus.success
            : ElsaStatus.danger,
      ),
      child: switch (state.status) {
        TrainingStatus.loading when overview == null =>
          const TrainingSkeleton(),
        TrainingStatus.failure when overview == null => ElsaScreenState(
          kind: ElsaScreenStateKind.error,
          title: s.trainingErrorTitle,
          message: s.trainingLoadFailed,
          actionLabel: s.retry,
          onAction: () => context.read<TrainingTodayBloc>().add(
            const TrainingTodayRetried(),
          ),
        ),
        _ => _Ready(state: state, overview: overview!, actions: actions),
      },
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({
    required this.state,
    required this.overview,
    required this.actions,
  });

  final TrainingTodayState state;
  final TodayOverview overview;
  final TrainingActions actions;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<TrainingTodayBloc>();
    final children = <Widget>[
      if (overview.hasPlan) ...[
        ElsaCarousel(
          semanticLabel: s.trainingCarousel,
          index: state.carouselPage,
          onChanged: (i) => bloc.add(TrainingCarouselPageChanged(i)),
          pages: [
            _PerformanceCard(overview: overview),
            _CoachCard(
              message: overview.coachMessage,
              onTalk: actions.openCoach,
            ),
            _RecoveryCard(state: state, actions: actions),
          ],
        ),
        _TodayPlanCard(
          session: overview.todaySession,
          onOpen: actions.openSession,
          onShareLocation: actions.shareLocation,
        ),
      ] else
        ElsaCtaCard(
          title: s.noPlanTitle,
          body: s.noPlanBody,
          actionLabel: s.wantTrainingPlan,
          onAction: actions.wantPlan,
        ),
      _LoadCalendarCard(
        weeks: state.loadWeeks,
        expanded: state.expandedWeek,
        hasPlan: overview.hasPlan,
        onOpenSession: actions.openSession,
      ),
      // Entrada provisional a objetivos y plan de carrera (propuesta).
      const TrainingEntryCard(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in children) ...[
          if (c != children.first) const SizedBox(height: ElsaSpace.space4),
          c,
        ],
      ],
    );
  }
}

class _PerformanceCard extends StatelessWidget {
  const _PerformanceCard({required this.overview});
  final TodayOverview overview;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final p = overview.performance;
    final y = overview.previousPerformance;
    return TrainingCard(
      titleWidget: TrainingOverline(s.performanceOverline),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(s.performanceTitle, style: context.elsaText.titleMd),
            ),
            const SizedBox(width: ElsaSpace.space2),
            ElsaBadge(
              label: s.readinessOf(p.readiness),
              status: switch (p.readiness) {
                Readiness.recovering => ElsaStatus.info,
                Readiness.optimal => ElsaStatus.success,
                Readiness.productive => ElsaStatus.warning,
                Readiness.strained => ElsaStatus.danger,
              },
            ),
          ],
        ),
        ElsaReadinessScale(
          labels: s.readinessLabels,
          index: p.readiness.index,
          semanticPrefix: s.readinessLabel,
        ),
        TrainingCaption(s.acwrRampUp(p.acwr, p.rampUp)),
        ElsaMetricGroup(
          metrics: [
            ElsaMetric(
              label: s.fitnessLabel,
              value: s.metricTrend(p.fitness, y.fitness),
            ),
            ElsaMetric(
              label: s.formLabel,
              value: s.metricTrend(p.form, y.form),
              tone: ElsaMetricTone.brand,
            ),
            ElsaMetric(
              label: s.fatigueLabel,
              value: s.metricTrend(p.fatigue, y.fatigue),
            ),
          ],
        ),
        TrainingCaption(s.trendArrowsHint),
      ],
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({required this.message, required this.onTalk});

  final String message;
  final VoidCallback onTalk;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return TrainingCard(
      titleWidget: TrainingOverline(s.homeCoachOverline),
      children: [
        Text(message, style: context.elsaText.bodyMd),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ElsaLinkArrow(label: s.homeTalkToCoach, onPressed: onTalk),
        ),
      ],
    );
  }
}

class _RecoveryCard extends StatelessWidget {
  const _RecoveryCard({required this.state, required this.actions});

  final TrainingTodayState state;
  final TrainingActions actions;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final recovery = state.overview!.recovery;
    if (recovery.hasData) {
      return TrainingCard(
        titleWidget: TrainingOverline(s.recoveryOverline),
        children: [
          ElsaListGroup(
            rows: [
              for (final m in recovery.metrics)
                ElsaListRow(
                  label: s.recoveryLabelOf(m),
                  value: s.recoveryValueOf(m),
                ),
            ],
          ),
        ],
      );
    }
    return TrainingCard(
      titleWidget: TrainingOverline(s.recoveryOverline),
      children: [
        Text(s.recoveryCoachTitle, style: context.elsaText.titleMd),
        TrainingCaption(s.recoveryCoachBody),
        ElsaButton(
          label: s.connectDevice,
          onPressed: actions.connectDevice,
          variant: ElsaButtonVariant.outlineBrand,
          expand: true,
        ),
        if (state.asksRecovery) _RecoveryForm(state: state),
      ],
    );
  }
}

/// «Completa tus métricas»: sueño, FC en reposo y HRV a mano.
class _RecoveryForm extends StatefulWidget {
  const _RecoveryForm({required this.state});
  final TrainingTodayState state;

  @override
  State<_RecoveryForm> createState() => _RecoveryFormState();
}

class _RecoveryFormState extends State<_RecoveryForm> {
  late final _sleep = TextEditingController(text: widget.state.sleep);
  late final _restingHr = TextEditingController(text: widget.state.restingHr);
  late final _hrv = TextEditingController(text: widget.state.hrv);

  @override
  void dispose() {
    _sleep.dispose();
    _restingHr.dispose();
    _hrv.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = widget.state;
    final bloc = context.read<TrainingTodayBloc>();
    void changed(RecoveryField f, String v) =>
        bloc.add(TrainingRecoveryFieldChanged(f, v));
    final digits = [FilteringTextInputFormatter.digitsOnly];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ElsaSpace.space2),
        Semantics(
          header: true,
          child: Text(s.recoveryFormTitle, style: context.elsaText.titleMd),
        ),
        const SizedBox(height: ElsaSpace.space3),
        ElsaTextField(
          label: s.recoverySleepLabel,
          controller: _sleep,
          errorText: s.recoveryError(state.sleepError),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          onChanged: (v) => changed(RecoveryField.sleep, v),
        ),
        const SizedBox(height: ElsaSpace.space3),
        ElsaTextField(
          label: s.recoveryRestingHrLabel,
          controller: _restingHr,
          errorText: s.recoveryError(state.restingHrError),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: digits,
          onChanged: (v) => changed(RecoveryField.restingHr, v),
        ),
        const SizedBox(height: ElsaSpace.space3),
        ElsaTextField(
          label: s.recoveryHrvLabel,
          controller: _hrv,
          errorText: s.recoveryError(state.hrvError),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: digits,
          onChanged: (v) => changed(RecoveryField.hrv, v),
          onSubmitted: (_) => bloc.add(const TrainingRecoverySubmitted()),
        ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(
          label: s.save,
          loading: state.saving,
          expand: true,
          onPressed: () => bloc.add(const TrainingRecoverySubmitted()),
        ),
        const SizedBox(height: ElsaSpace.space2),
        Center(
          child: ElsaTextLink(
            label: s.recoveryUnknown,
            onPressed: () => bloc.add(const TrainingRecoveryDismissed()),
          ),
        ),
      ],
    );
  }
}

class _TodayPlanCard extends StatelessWidget {
  const _TodayPlanCard({
    required this.session,
    required this.onOpen,
    required this.onShareLocation,
  });

  final PlannedSession? session;
  final ValueChanged<String> onOpen;
  final VoidCallback onShareLocation;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final x = session;
    if (x == null) {
      return TrainingCard(
        title: s.todayPlanTitle,
        children: [
          Text(s.homeRestTitle, style: context.elsaText.titleMd),
          TrainingCaption(s.restDayBody),
        ],
      );
    }
    return TrainingCard(
      title: s.todayPlanTitle,
      trailing: x.status == SessionStatus.planned
          ? null
          : ElsaBadge(
              label: s.sessionStatusLabel(x.status),
              status: x.status == SessionStatus.done
                  ? ElsaStatus.success
                  : ElsaStatus.warning,
            ),
      children: [
        Text(s.sessionNameOf(x), style: context.elsaText.titleMd),
        TrainingCaption(s.todaySessionDetail(x.minutes, x.mainZone)),
        ElsaButton(
          label: s.seeDetails,
          expand: true,
          onPressed: () => onOpen(x.id),
        ),
        if (x.status == SessionStatus.planned)
          ElsaButton(
            label: s.shareLocation, // propuesto: entrada a ACT-007
            expand: true,
            variant: ElsaButtonVariant.outlineNeutral,
            onPressed: onShareLocation,
          ),
      ],
    );
  }
}

class _LoadCalendarCard extends StatelessWidget {
  const _LoadCalendarCard({
    required this.weeks,
    required this.expanded,
    required this.hasPlan,
    required this.onOpenSession,
  });

  final List<LoadWeek> weeks;
  final DateTime? expanded;
  final bool hasPlan;
  final ValueChanged<String> onOpenSession;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<TrainingTodayBloc>();

    List<ElsaLoadDay> days(LoadWeek w) {
      if (!hasPlan) return [ElsaLoadDay(label: s.allWeek, value: s.noSessions)];
      return [
        for (var i = 0; i < 7; i++)
          () {
            final day = DateTime(
              w.weekStart.year,
              w.weekStart.month,
              w.weekStart.day + i,
            );
            final sessions = w.sessionsOn(i);
            return ElsaLoadDay(
              label: s.dayShort(day),
              value: sessions.isEmpty
                  ? s.noSessions
                  : sessions
                        .map(
                          (x) => s.sessionLine(s.sessionNameOf(x), x.minutes),
                        )
                        .join(' · '),
              onTap: sessions.isEmpty
                  ? null
                  : () => onOpenSession(sessions.first.id),
            );
          }(),
      ];
    }

    final rows = [
      for (final w in weeks)
        () {
          final current = w.current;
          final range = s.weekRange(w.weekStart, w.weekEnd);
          return ElsaLoadWeek(
            label: current ? s.openWeek(range) : range,
            value: s.loadWeekValue(w, current: current),
            current: current,
            days: days(w),
          );
        }(),
    ];
    final index = weeks.indexWhere((w) => w.weekStart == expanded);
    return TrainingCard(
      title: s.loadCalendarTitle,
      children: [
        ElsaLoadCalendar(
          weeks: rows,
          expandedIndex: index < 0 ? null : index,
          onToggle: (i) =>
              bloc.add(TrainingLoadWeekToggled(weeks[i].weekStart)),
        ),
      ],
    );
  }
}
