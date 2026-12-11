import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/preferences/preferences_bloc.dart';
import '../bloc/profile_form_status.dart';
import '../widgets/profile_form_scaffold.dart';
import '../widgets/profile_texts.dart';

/// `PER-014 · Preferencias`: km o millas (solo distancias; peso y estatura
/// siguen en kg y cm), deporte principal y notificaciones.
class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<PreferencesBloc>()..add(const PreferencesStarted()),
    child: _PreferencesView(onToggleTheme: onToggleTheme),
  );
}

class _PreferencesView extends StatelessWidget {
  const _PreferencesView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<PreferencesBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<PreferencesBloc, PreferencesState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == ProfileFormStatus.saved,
          listener: (context, _) =>
              popWithOutcome(context, ProfileSaveOutcome.saved),
        ),
        BlocListener<PreferencesBloc, PreferencesState>(
          listenWhen: (a, b) => a.saveFailedId != b.saveFailedId,
          listener: (context, _) => showSaveError(context),
        ),
      ],
      child: BlocBuilder<PreferencesBloc, PreferencesState>(
        builder: (context, state) {
          final f = state.form;
          final n = f.notifications;
          void notify(bool events, bool clubs, bool reminders) => bloc.add(
            PreferencesNotificationsChanged(
              n.copyWith(
                events: events,
                clubs: clubs,
                trainingReminders: reminders,
              ),
            ),
          );
          return ProfileFormScaffold(
            title: s.preferencesTitle,
            status: state.status,
            dirty: state.isDirty,
            onToggleTheme: onToggleTheme,
            onRetry: () => bloc.add(const PreferencesStarted()),
            onSave: () => bloc.add(const PreferencesSubmitted()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElsaSegmented(
                  options: distanceUnitOptions(s),
                  selected: f.distanceUnit,
                  semanticLabel: s.distanceUnitLabel,
                  onChanged: (u) => bloc.add(PreferencesUnitChanged(u)),
                ),
                const ProfileGap(large: true),
                ElsaListGroup(
                  rows: [
                    ElsaListRow(
                      label: s.mainSportLabel,
                      value: sportOptions(s)[f.mainSport]!,
                      // Propuesto: elegir el deporte aún no está.
                      onTap: () =>
                          showElsaToast(context, message: s.comingSoon),
                    ),
                  ],
                ),
                const ProfileGap(large: true),
                Semantics(
                  header: true,
                  child: Text(
                    s.notificationsTitle,
                    style: context.elsaText.titleMd,
                  ),
                ),
                const SizedBox(height: ElsaSpace.space2),
                ElsaCheckbox(
                  value: n.events,
                  label: s.notifyEvents,
                  onChanged: (v) => notify(v, n.clubs, n.trainingReminders),
                ),
                ElsaCheckbox(
                  value: n.clubs,
                  label: s.notifyClubs,
                  onChanged: (v) => notify(n.events, v, n.trainingReminders),
                ),
                ElsaCheckbox(
                  value: n.trainingReminders,
                  label: s.notifyTrainingReminders,
                  onChanged: (v) => notify(n.events, n.clubs, v),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
