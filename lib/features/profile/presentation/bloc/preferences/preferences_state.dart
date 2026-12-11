part of 'preferences_bloc.dart';

bool _samePrefs(ProfilePreferences a, ProfilePreferences b) =>
    a.distanceUnit == b.distanceUnit &&
    a.mainSport == b.mainSport &&
    a.notifications.events == b.notifications.events &&
    a.notifications.clubs == b.notifications.clubs &&
    a.notifications.trainingReminders == b.notifications.trainingReminders;

final class PreferencesState {
  const PreferencesState({
    this.status = ProfileFormStatus.loading,
    this.initial = const ProfilePreferences(),
    this.form = const ProfilePreferences(),
    this.saveFailedId = 0,
  });

  final ProfileFormStatus status;
  final ProfilePreferences initial;
  final ProfilePreferences form;
  final int saveFailedId;

  bool get isSaving => status == ProfileFormStatus.saving;
  bool get isDirty => !_samePrefs(form, initial);

  PreferencesState copyWith({
    ProfileFormStatus? status,
    ProfilePreferences? initial,
    ProfilePreferences? form,
    int? saveFailedId,
  }) => PreferencesState(
    status: status ?? this.status,
    initial: initial ?? this.initial,
    form: form ?? this.form,
    saveFailedId: saveFailedId ?? this.saveFailedId,
  );
}
