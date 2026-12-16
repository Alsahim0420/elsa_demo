import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../notifications/domain/validators/quiet_hours_validator.dart';
import '../../domain/entities/profile.dart';
import '../../../notifications/presentation/bloc/notification_permission/notification_permission_bloc.dart';
import '../bloc/preferences/preferences_bloc.dart';
import '../bloc/profile_form_status.dart';
import '../widgets/profile_form_scaffold.dart';
import '../widgets/profile_texts.dart';

/// `PER-014 · Preferencias`: km o millas (solo distancias; peso y estatura
/// siguen en kg y cm), deporte principal y notificaciones. Es la única
/// fuente de las preferencias de notificación (Penpot · 13 las lee de aquí).
/// Propuestos: social, retos, coach, horario de silencio y el estado del
/// permiso del teléfono.
class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => sl<PreferencesBloc>()..add(const PreferencesStarted()),
      ),
      BlocProvider(
        create: (_) =>
            sl<NotificationPermissionBloc>()..add(const PermissionStarted()),
      ),
    ],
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
          void notify(NotificationPrefs value) =>
              bloc.add(PreferencesNotificationsChanged(value));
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
                  onChanged: (v) => notify(n.copyWith(events: v)),
                ),
                ElsaCheckbox(
                  value: n.clubs,
                  label: s.notifyClubs,
                  onChanged: (v) => notify(n.copyWith(clubs: v)),
                ),
                ElsaCheckbox(
                  value: n.trainingReminders,
                  label: s.notifyTrainingReminders,
                  onChanged: (v) => notify(n.copyWith(trainingReminders: v)),
                ),
                ElsaCheckbox(
                  value: n.challenges,
                  label: s.notifyChallenges,
                  onChanged: (v) => notify(n.copyWith(challenges: v)),
                ),
                ElsaCheckbox(
                  value: n.social,
                  label: s.notifySocial,
                  onChanged: (v) => notify(n.copyWith(social: v)),
                ),
                ElsaCheckbox(
                  value: n.coach,
                  label: s.notifyCoach,
                  onChanged: (v) => notify(n.copyWith(coach: v)),
                ),
                const ProfileGap(),
                ElsaCheckbox(
                  value: n.quietHours.enabled,
                  label: s.quietHoursLabel,
                  onChanged: (v) => notify(
                    n.copyWith(quietHours: n.quietHours.copyWith(enabled: v)),
                  ),
                ),
                if (n.quietHours.enabled) _QuietHoursFields(state: state),
                const ProfileGap(),
                const _PushPermissionRow(),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// «Desde» y «Hasta» del horario de silencio (propuesto).
class _QuietHoursFields extends StatefulWidget {
  const _QuietHoursFields({required this.state});

  final PreferencesState state;

  @override
  State<_QuietHoursFields> createState() => _QuietHoursFieldsState();
}

class _QuietHoursFieldsState extends State<_QuietHoursFields> {
  late final _start = TextEditingController(text: widget.state.quietStart);
  late final _end = TextEditingController(text: widget.state.quietEnd);

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  String? _error(QuietHoursError? e) => switch (e) {
    null => null,
    QuietHoursError.invalidTime => context.strings.quietHoursInvalid,
    QuietHoursError.sameTime => context.strings.quietHoursSame,
  };

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<PreferencesBloc>();
    final state = widget.state;
    return Padding(
      padding: const EdgeInsets.only(top: ElsaSpace.space2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ElsaTimeField(
                  controller: _start,
                  label: s.quietHoursFrom,
                  errorText: _error(state.quietStartError),
                  onChanged: (v) =>
                      bloc.add(PreferencesQuietTimeChanged(start: v)),
                ),
              ),
              const SizedBox(width: ElsaSpace.space3),
              Expanded(
                child: ElsaTimeField(
                  controller: _end,
                  label: s.quietHoursTo,
                  errorText: _error(state.quietEndError),
                  onChanged: (v) =>
                      bloc.add(PreferencesQuietTimeChanged(end: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: ElsaSpace.space2),
          Text(
            s.quietHoursHint,
            style: context.elsaText.label.copyWith(
              color: context.elsaColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado del permiso del teléfono (propuesto): sin pedir, un botón para
/// activarlo; negado, cómo activarlo en Ajustes (sin volver a pedirlo).
class _PushPermissionRow extends StatelessWidget {
  const _PushPermissionRow();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocBuilder<NotificationPermissionBloc, NotificationPermissionState>(
      builder: (context, state) {
        if (state.granted) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElsaNotice(
              message: state.denied ? s.pushDeniedNotice : s.pushOffNotice,
              kind: ElsaNoticeKind.info,
            ),
            const SizedBox(height: ElsaSpace.space2),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ElsaButton(
                label: state.denied ? s.pushOpenSettings : s.pushTitle,
                variant: ElsaButtonVariant.outlineNeutralMd,
                loading: state.requesting,
                onPressed: state.denied
                    // Abrir Ajustes necesita un paquete (por decidir).
                    ? () => showElsaToast(
                        context,
                        message: s.comingSoon,
                        status: ElsaStatus.info,
                      )
                    : () => context.read<NotificationPermissionBloc>().add(
                        const PermissionRequested(),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
