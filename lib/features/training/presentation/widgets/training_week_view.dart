import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/performance.dart';
import '../../domain/entities/training_overview.dart';
import '../../domain/entities/week_volume.dart';
import '../../domain/entities/zones.dart';
import '../bloc/training_week/training_week_bloc.dart';
import 'training_card.dart';
import 'training_texts.dart';

/// Entreno · Semana (ENT-011…016): volumen, balance de cargas, zonas y
/// gestión del rendimiento.
class TrainingWeekView extends StatelessWidget {
  const TrainingWeekView({super.key, required this.onGeneratePlan});

  /// «Generar mi plan»: elegir un objetivo.
  final VoidCallback onGeneratePlan;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<TrainingWeekBloc>().state;
    final analysis = state.analysis;
    if (analysis == null) {
      return state.status == TrainingStatus.failure
          ? _error(context)
          : const TrainingSkeleton();
    }
    final loading = state.status == TrainingStatus.loading;
    final children = <Widget>[
      _VolumeCard(
        state: state,
        analysis: analysis,
        onGeneratePlan: onGeneratePlan,
      ),
      if (state.status == TrainingStatus.failure)
        _error(context)
      else if (!analysis.hasPlan)
        ElsaScreenState(
          kind: ElsaScreenStateKind.empty,
          title: s.noDataTitle,
          message: s.noWeekData,
          actionLabel: s.generatePlan,
          onAction: onGeneratePlan,
        )
      else ...[
        _BalanceCard(analysis: analysis),
        _ZonesCard(source: state.zonesSource, zones: analysis.zones),
        _TrendCard(state: state),
      ],
    ];
    return AnimatedOpacity(
      opacity: loading ? ElsaOpacity.inactive : 1,
      duration: ElsaMotion.durationOf(context, ElsaMotion.fast),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in children) ...[
            if (c != children.first) const SizedBox(height: ElsaSpace.space4),
            c,
          ],
        ],
      ),
    );
  }

  Widget _error(BuildContext context) {
    final s = context.strings;
    return ElsaScreenState(
      kind: ElsaScreenStateKind.error,
      title: s.trainingErrorTitle,
      message: s.trainingLoadFailed,
      actionLabel: s.retry,
      onAction: () =>
          context.read<TrainingWeekBloc>().add(const TrainingWeekRetried()),
    );
  }
}

class _VolumeCard extends StatelessWidget {
  const _VolumeCard({
    required this.state,
    required this.analysis,
    required this.onGeneratePlan,
  });

  final TrainingWeekState state;
  final WeekAnalysis analysis;
  final VoidCallback onGeneratePlan;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<TrainingWeekBloc>();
    final v = analysis.volume;
    final m = state.metric;
    final end = DateTime(
      v.weekStart.year,
      v.weekStart.month,
      v.weekStart.day + 6,
    );
    final done = s.volumeValue(m, v.done(m));
    final planned = s.volumeValue(m, v.planned(m));
    final fraction = v.compliance(m);
    final days = v.days(m);

    return TrainingCard(
      title: s.volumeTitle,
      children: [
        ElsaSegmented<VolumeMetric>(
          options: s.volumeMetricOptions,
          selected: m,
          semanticLabel: s.volumeTitle,
          onChanged: (x) => bloc.add(TrainingVolumeMetricChanged(x)),
        ),
        ElsaWeekSwitcher(
          label: s.weekRange(v.weekStart, end),
          previousLabel: s.previousWeek,
          nextLabel: s.nextWeek,
          onPrevious: state.canGoBack
              ? () => bloc.add(const TrainingWeekShifted(-1))
              : null,
          onNext: () => bloc.add(const TrainingWeekShifted(1)),
        ),
        if (state.weekOffset != 0)
          Center(
            child: ElsaTextLink(
              label: s.thisWeek,
              onPressed: () => bloc.add(const TrainingCurrentWeekRequested()),
            ),
          ),
        ElsaMetricGroup(
          metrics: [
            ElsaMetric(
              label: s.volumeDone,
              value: done,
              tone: ElsaMetricTone.brand,
            ),
            ElsaMetric(label: s.volumePlanned, value: planned),
            ElsaMetric(label: s.volumeCompliance, value: s.percent(fraction)),
          ],
        ),
        TrainingCaption(s.compliance(fraction)),
        ElsaTrackColumns(
          days: [
            for (var i = 0; i < 7; i++)
              ElsaTrackDay(
                label: s.weekdayInitials[i],
                done: days[i].done,
                planned: days[i].planned,
                missed: days[i].missed,
                highlighted:
                    v.isCurrent && days[i].day.weekday == v.today.weekday,
              ),
          ],
          doneLabel: s.volumeDone,
          plannedLabel: s.volumePlanned,
          missedLabel: s.legendMissed,
          semanticLabel: s.volumeSummary(done, planned, fraction),
        ),
        if (v.isFuture && v.isEmpty)
          ElsaButton(
            label: s.generatePlan,
            onPressed: onGeneratePlan,
            variant: ElsaButtonVariant.outlineBrand,
            expand: true,
          ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.analysis});
  final WeekAnalysis analysis;

  void _help(BuildContext context) {
    final s = context.strings;
    showElsaSheet<void>(
      context: context,
      builder: (sheet) => ElsaSheet(
        title: s.balanceTitle,
        message: s.balanceHelp,
        children: [
          ElsaButton(
            label: s.understood,
            expand: true,
            onPressed: () => Navigator.of(sheet).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = context.elsaColors;
    final b = analysis.balance;
    final series = analysis.balanceSeries;
    return TrainingCard(
      title: s.balanceTitle,
      trailing: ElsaTextLink(
        label: s.howItWorks,
        size: ElsaTextLinkSize.small,
        onPressed: () => _help(context),
      ),
      children: [
        TrainingCaption(s.balanceSubtitle),
        if (b == null)
          TrainingCaption(s.noWeekData)
        else ...[
          ElsaMetricGroup(
            metrics: [
              ElsaMetric(label: s.fitnessLabel, value: '${b.fitness}'),
              ElsaMetric(label: s.fatigueLabel, value: '${b.fatigue}'),
              ElsaMetric(
                label: s.formLabel,
                value: '${b.form}',
                tone: ElsaMetricTone.brand,
              ),
            ],
          ),
          if (series.length > 1)
            ElsaLineChart(
              semanticLabel: s.chartSummary(s.balanceSubtitle, series.length),
              firstLabel: s.chartDay(series.first.date),
              lastLabel: s.chartDay(series.last.date),
              series: [
                ElsaLineSeries(
                  label: s.fitnessLabel,
                  values: [for (final p in series) p.fitness],
                  color: c.statusInfoFg,
                ),
                ElsaLineSeries(
                  label: s.fatigueLabel,
                  values: [for (final p in series) p.fatigue],
                  color: c.dataHeartRate,
                ),
              ],
            ),
          Text(
            s.acwrWithBand(b.acwr, s.acwrBandOf(b.acwrBand)),
            style: context.elsaText.bodySmMedium,
          ),
          TrainingCaption(s.rampUpLine(b.rampUp)),
        ],
      ],
    );
  }
}

class _ZonesCard extends StatelessWidget {
  const _ZonesCard({required this.source, required this.zones});

  final ZonesSource source;
  final WeekZones? zones;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final z = zones;
    return TrainingCard(
      titleWidget: Builder(
        builder: (anchor) => ElsaPressable(
          semanticLabel: s.zonesNoticeHint,
          onTap: () => showElsaChartNotice(
            context: context,
            anchor: anchor,
            title: s.zonesNoticeTitle,
            message: s.zonesNoticeBody,
          ),
          builder: (_, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space1),
            child: Row(
              children: [
                Flexible(
                  child: Text(s.zonesTitle, style: context.elsaText.titleMd),
                ),
                const SizedBox(width: ElsaSpace.space1_5),
                Icon(
                  ElsaIcons.info,
                  size: ElsaSize.iconSm,
                  color: context.elsaColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
      children: [
        ElsaSegmented<ZonesSource>(
          options: {
            ZonesSource.heartRate: s.zonesHeartRate,
            ZonesSource.power: s.zonesPower,
          },
          selected: source,
          semanticLabel: s.zonesTitle,
          onChanged: (x) => context.read<TrainingWeekBloc>().add(
            TrainingZonesSourceChanged(x),
          ),
        ),
        if (source == ZonesSource.power)
          TrainingCaption(s.zonesPowerSoon)
        else if (z == null)
          TrainingCaption(s.noWeekData)
        else ...[
          TrainingCaption(s.zonesSubtitle(z.maxHr)),
          for (final zone in z.zones)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElsaProgressBar(
                  value: zone.share,
                  label: s.zoneName(zone.number),
                  valueLabel: s.percent(zone.share),
                ),
                const SizedBox(height: ElsaSpace.space1),
                Text(
                  s.zoneRange(zone.fromBpm, zone.toBpm),
                  style: context.elsaText.caption.copyWith(
                    color: context.elsaColors.textSecondary,
                  ),
                ),
              ],
            ),
        ],
      ],
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.state});
  final TrainingWeekState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = context.elsaColors;
    final trend = state.trend;
    return TrainingCard(
      title: s.trendTitle,
      children: [
        ElsaSegmented<TrendRange>(
          options: s.trendRangeOptions,
          selected: state.range,
          semanticLabel: s.trendTitle,
          onChanged: (r) => context.read<TrainingWeekBloc>().add(
            TrainingTrendRangeChanged(r),
          ),
        ),
        switch (state.trendStatus) {
          TrainingStatus.loading => const ElsaSkeleton(
            height: ElsaLineChart.height,
            borderRadius: ElsaRadius.mdAll,
          ),
          TrainingStatus.failure => ElsaNotice(
            message: s.trainingLoadFailed,
            kind: ElsaNoticeKind.danger,
          ),
          TrainingStatus.ready => ElsaLineChart(
            key: ValueKey(state.range),
            semanticLabel: s.chartSummary(s.trendTitle, trend.length),
            zeroLine: true,
            firstLabel: trend.isEmpty ? null : s.chartDay(trend.first.date),
            lastLabel: trend.isEmpty ? null : s.chartDay(trend.last.date),
            series: [
              ElsaLineSeries(
                label: s.fitnessLabel,
                values: [for (final p in trend) p.fitness],
                color: c.statusInfoFg,
              ),
              ElsaLineSeries(
                label: s.fatigueLabel,
                values: [for (final p in trend) p.fatigue],
                color: c.dataHeartRate,
              ),
              ElsaLineSeries(
                label: s.formLabel,
                values: [for (final p in trend) p.form],
                color: c.dataPrimary,
              ),
              ElsaLineSeries(
                label: s.acwrLabel,
                values: [for (final p in trend) p.acwr],
                color: c.dataPower,
                secondary: true,
              ),
            ],
          ),
        },
      ],
    );
  }
}
