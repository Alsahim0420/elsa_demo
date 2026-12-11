import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/profile.dart';
import '../bloc/profile_form_status.dart';
import '../bloc/zones/zones_bloc.dart';
import '../widgets/profile_field.dart';
import '../widgets/profile_form_scaffold.dart';
import '../widgets/profile_texts.dart';

/// `PER-012 · Zonas de entrenamiento`: estimadas o propias, la edición del
/// umbral, el aviso de 90 días y «Carrera y natación» sin zonas.
///
/// Propuestos (no están en Penpot): zonas de frecuencia cardiaca, «Editar
/// zonas», el final de cada zona editable y «Restablecer estimadas».
class ZonesPage extends StatelessWidget {
  const ZonesPage({
    super.key,
    this.args = const ZonesArgs(),
    this.onToggleTheme,
  });

  final ZonesArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<ZonesBloc>()
          ..add(ZonesStarted(sport: args.sport, metric: args.metric)),
    child: _ZonesView(onToggleTheme: onToggleTheme),
  );
}

class _ZonesView extends StatelessWidget {
  const _ZonesView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ZonesBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<ZonesBloc, ZonesState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == ProfileFormStatus.saved,
          listener: (context, _) =>
              popWithOutcome(context, ProfileSaveOutcome.planMayChange),
        ),
        BlocListener<ZonesBloc, ZonesState>(
          listenWhen: (a, b) => a.saveFailedId != b.saveFailedId,
          listener: (context, _) => showSaveError(context),
        ),
        BlocListener<ZonesBloc, ZonesState>(
          listenWhen: (a, b) => a.resetId != b.resetId,
          listener: (context, _) =>
              showElsaToast(context, message: s.zonesResetDone),
        ),
      ],
      child: BlocBuilder<ZonesBloc, ZonesState>(
        builder: (context, state) => ProfileFormScaffold(
          title: s.trainingZonesTitle,
          status: state.status,
          dirty: state.isDirty,
          canSave: state.editing,
          onToggleTheme: onToggleTheme,
          onRetry: () =>
              bloc.add(ZonesStarted(sport: state.sport, metric: state.metric)),
          onSave: () => bloc.add(const ZonesSubmitted()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElsaSegmented(
                options: sportOptions(s),
                selected: state.sport,
                semanticLabel: s.sportLabel,
                onChanged: (ProfileSport x) => bloc.add(ZonesSportChanged(x)),
              ),
              const ProfileGap(),
              if (!state.hasSport || state.set == null)
                ElsaScreenState(
                  kind: ElsaScreenStateKind.empty,
                  title: s.zonesEmptyTitle,
                  message: s.zonesEmptyMessage,
                )
              else
                _Zones(state: state, set: state.set!),
            ],
          ),
        ),
      ),
    );
  }
}

class _Zones extends StatelessWidget {
  const _Zones({required this.state, required this.set});

  final ZonesState state;
  final ZoneSet set;

  Future<void> _confirmReset(BuildContext context) async {
    final s = context.strings;
    final bloc = context.read<ZonesBloc>();
    final ok = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: s.zonesResetTitle,
        message: s.zonesResetMessage,
        primaryLabel: s.zonesResetConfirm,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: s.cancel,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    );
    if (ok ?? false) bloc.add(const ZonesResetConfirmed());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ZonesBloc>();
    final metric = state.metric;
    final unit = zoneUnit(s, metric);
    final zones = state.zones;
    final custom = set.source == ZoneSource.custom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: ElsaSpace.space2,
          runSpacing: ElsaSpace.space2,
          children: [
            ElsaChip(
              label: s.zonesPower,
              selected: metric == ZoneMetric.power,
              onSelected: (_) =>
                  bloc.add(const ZonesMetricChanged(ZoneMetric.power)),
            ),
            ElsaChip(
              label: s.zonesHeartRateLong,
              selected: metric == ZoneMetric.heartRate,
              onSelected: (_) =>
                  bloc.add(const ZonesMetricChanged(ZoneMetric.heartRate)),
            ),
          ],
        ),
        const ProfileGap(),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ElsaBadge(
            label: custom
                ? s.zonesCustom(set.updatedAt)
                : s.zonesEstimated(set.updatedAt),
            status: custom ? ElsaStatus.success : ElsaStatus.info,
          ),
        ),
        if (state.needsReview) ...[
          const ProfileGap(),
          ElsaNotice(
            message: s.profileZonesReviewBody,
            kind: ElsaNoticeKind.warning,
          ),
        ],
        const ProfileGap(large: true),
        Semantics(
          header: true,
          child: Text(s.zonesMine, style: context.elsaText.titleMd),
        ),
        const SizedBox(height: ElsaSpace.space3),
        if (state.editing) ...[
          ProfileField(
            label: switch (metric) {
              ZoneMetric.power => s.zonesThresholdFieldPower,
              ZoneMetric.heartRate => s.zonesThresholdFieldHeartRate,
            },
            value: state.thresholdText,
            keyboardType: TextInputType.number,
            inputFormatters: ProfileField.integerFormatters,
            errorText: profileErrorText(
              s,
              state.thresholdError,
              metric: metric,
            ),
            onChanged: (v) => bloc.add(ZonesThresholdChanged(v)),
          ),
          const ProfileGap(),
        ],
        ElsaZoneList(
          header: state.editing ? null : thresholdText(s, set),
          zones: [
            for (var i = 0; i < zones.length; i++)
              ElsaZoneItem(
                name: zoneTitle(s, metric, i),
                range: zoneRangeText(s, metric, zones[i]),
                editor: state.editing && i < zones.length - 1
                    ? ProfileField(
                        key: ValueKey('zone-end-$i'),
                        label: s.zoneEndLabel(unit),
                        value: state.endTexts[i],
                        keyboardType: TextInputType.number,
                        inputFormatters: ProfileField.integerFormatters,
                        errorText: profileErrorText(s, state.endError(i)),
                        onChanged: (v) => bloc.add(ZonesEndChanged(i, v)),
                      )
                    : null,
              ),
          ],
        ),
        if (!state.editing) ...[
          const ProfileGap(),
          ElsaButton(
            label: s.zonesEdit,
            variant: ElsaButtonVariant.outlineBrand,
            expand: true,
            onPressed: () => bloc.add(const ZonesEditStarted()),
          ),
          if (custom) ...[
            const SizedBox(height: ElsaSpace.space2),
            ElsaButton(
              label: s.zonesReset,
              variant: ElsaButtonVariant.text,
              expand: true,
              onPressed: state.isSaving ? null : () => _confirmReset(context),
            ),
          ],
        ],
      ],
    );
  }
}
