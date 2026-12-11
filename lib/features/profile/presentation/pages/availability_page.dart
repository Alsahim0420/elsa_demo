import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/profile.dart';
import '../bloc/availability/availability_bloc.dart';
import '../bloc/profile_form_status.dart';
import '../widgets/profile_field.dart';
import '../widgets/profile_form_scaffold.dart';
import '../widgets/profile_texts.dart';

/// `PER-013 · Disponibilidad semanal`: una card por día con Mañana, Tarde
/// y Noche y las horas máximas («MÁX.»).
class AvailabilityPage extends StatelessWidget {
  const AvailabilityPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<AvailabilityBloc>()..add(const AvailabilityStarted()),
    child: _AvailabilityView(onToggleTheme: onToggleTheme),
  );
}

class _AvailabilityView extends StatelessWidget {
  const _AvailabilityView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<AvailabilityBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<AvailabilityBloc, AvailabilityState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == ProfileFormStatus.saved,
          listener: (context, _) =>
              popWithOutcome(context, ProfileSaveOutcome.planMayChange),
        ),
        BlocListener<AvailabilityBloc, AvailabilityState>(
          listenWhen: (a, b) => a.saveFailedId != b.saveFailedId,
          listener: (context, _) => showSaveError(context),
        ),
      ],
      child: BlocBuilder<AvailabilityBloc, AvailabilityState>(
        builder: (context, state) => ProfileFormScaffold(
          title: s.weeklyAvailabilityTitle,
          status: state.status,
          dirty: state.isDirty,
          onToggleTheme: onToggleTheme,
          onRetry: () => bloc.add(const AvailabilityStarted()),
          onSave: () => bloc.add(const AvailabilitySubmitted()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.hasBlankDays) ...[
                ElsaNotice(
                  message: s.availabilityBlankNotice,
                  kind: ElsaNoticeKind.info,
                ),
                const ProfileGap(),
              ],
              for (var i = 0; i < state.days.length; i++) ...[
                if (i > 0) const SizedBox(height: ElsaSpace.space3),
                _DayCard(index: i, state: state),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.index, required this.state});

  final int index;
  final AvailabilityState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<AvailabilityBloc>();
    final day = state.days[index];
    return ElsaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              s.weekdayTitles[index],
              style: context.elsaText.titleMd,
            ),
          ),
          const SizedBox(height: ElsaSpace.space3),
          Wrap(
            spacing: ElsaSpace.space2,
            runSpacing: ElsaSpace.space2,
            children: [
              for (final slot in DaySlot.values)
                ElsaChip(
                  label: slotLabel(s, slot),
                  dense: true,
                  selected: day.slots.contains(slot),
                  onSelected: (_) =>
                      bloc.add(AvailabilitySlotToggled(index, slot)),
                ),
            ],
          ),
          const SizedBox(height: ElsaSpace.space3),
          ProfileField(
            label: s.maxHoursLabel,
            value: day.hours,
            placeholder: s.maxHoursPlaceholder,
            keyboardType: ProfileField.decimal,
            inputFormatters: ProfileField.decimalFormatters,
            errorText: profileErrorText(s, state.hoursError(index)),
            onChanged: (v) => bloc.add(AvailabilityHoursChanged(index, v)),
          ),
        ],
      ),
    );
  }
}
