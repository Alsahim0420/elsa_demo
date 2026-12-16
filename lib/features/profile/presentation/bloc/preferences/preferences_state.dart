part of 'preferences_bloc.dart';

bool _samePrefs(ProfilePreferences a, ProfilePreferences b) =>
    a.distanceUnit == b.distanceUnit &&
    a.mainSport == b.mainSport &&
    a.notifications == b.notifications;

final class PreferencesState {
  const PreferencesState({
    this.status = ProfileFormStatus.loading,
    this.initial = const ProfilePreferences(),
    this.form = const ProfilePreferences(),
    this.quietStart = '22:00',
    this.quietEnd = '07:00',
    this.quietStartError,
    this.quietEndError,
    this.saveFailedId = 0,
  });

  final ProfileFormStatus status;
  final ProfilePreferences initial;
  final ProfilePreferences form;

  /// Horario de silencio como se escribe («HH:MM»).
  final String quietStart;
  final String quietEnd;
  final QuietHoursError? quietStartError;
  final QuietHoursError? quietEndError;
  final int saveFailedId;

  bool get isSaving => status == ProfileFormStatus.saving;

  QuietHours get _quiet => initial.notifications.quietHours;

  bool get isDirty =>
      !_samePrefs(form, initial) ||
      quietStart != QuietHoursValidator.format(_quiet.start) ||
      quietEnd != QuietHoursValidator.format(_quiet.end);

  PreferencesState copyWith({
    ProfileFormStatus? status,
    ProfilePreferences? initial,
    ProfilePreferences? form,
    String? quietStart,
    String? quietEnd,
    QuietHoursError? Function()? quietStartError,
    QuietHoursError? Function()? quietEndError,
    int? saveFailedId,
  }) => PreferencesState(
    status: status ?? this.status,
    initial: initial ?? this.initial,
    form: form ?? this.form,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
    quietStartError: quietStartError != null
        ? quietStartError()
        : this.quietStartError,
    quietEndError: quietEndError != null ? quietEndError() : this.quietEndError,
    saveFailedId: saveFailedId ?? this.saveFailedId,
  );
}
