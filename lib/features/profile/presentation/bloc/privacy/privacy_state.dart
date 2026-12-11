part of 'privacy_bloc.dart';

final class PrivacyState {
  const PrivacyState({
    this.status = ProfileFormStatus.loading,
    this.isMinor = false,
    this.initial = const PrivacySettings(),
    this.form = const PrivacySettings(),
    this.saveFailedId = 0,
  });

  final ProfileFormStatus status;

  /// Menor de 18: «Por tu edad, tu perfil solo lo ven tus seguidores.»
  final bool isMinor;
  final PrivacySettings initial;
  final PrivacySettings form;
  final int saveFailedId;

  bool get isSaving => status == ProfileFormStatus.saving;
  bool get isDirty =>
      form.profile != initial.profile || form.activities != initial.activities;

  PrivacyState copyWith({
    ProfileFormStatus? status,
    bool? isMinor,
    PrivacySettings? initial,
    PrivacySettings? form,
    int? saveFailedId,
  }) => PrivacyState(
    status: status ?? this.status,
    isMinor: isMinor ?? this.isMinor,
    initial: initial ?? this.initial,
    form: form ?? this.form,
    saveFailedId: saveFailedId ?? this.saveFailedId,
  );
}
