part of 'club_form_bloc.dart';

enum ClubFormStatus { loading, loadFailed, editing, saving, saved }

final class ClubFormState {
  const ClubFormState({
    this.status = ClubFormStatus.loading,
    this.clubId,
    this.club,
    this.draft = const ClubDraft(),
    this.showErrors = false,
    this.failure,
    this.logoFailedId = 0,
  });

  final ClubFormStatus status;

  /// El que se edita; `null` al crear.
  final String? clubId;

  /// El que se edita o, con [ClubFormStatus.saved], como quedó.
  final Club? club;
  final ClubDraft draft;
  final bool showErrors;
  final ClubFailure? failure;

  /// Sube cada vez que elegir logo no está disponible.
  final int logoFailedId;

  bool get editing => clubId != null;

  bool get dirty {
    if (status != ClubFormStatus.editing && status != ClubFormStatus.saving) {
      return false;
    }
    final c = club;
    return draft != (c == null ? const ClubDraft() : ClubDraft.of(c));
  }

  ClubFieldError? get _name => ClubValidators.name(draft.name);
  ClubFieldError? get _description =>
      ClubValidators.description(draft.description);
  ClubFieldError? get _city => ClubValidators.place(draft.city);

  ClubFieldError? get nameError => showErrors ? _name : null;
  ClubFieldError? get descriptionError => showErrors ? _description : null;
  ClubFieldError? get cityError => showErrors ? _city : null;
  bool get isValid => _name == null && _description == null && _city == null;

  ClubFormState copyWith({
    ClubFormStatus? status,
    String? clubId,
    Club? club,
    ClubDraft? draft,
    bool? showErrors,
    ClubFailure? Function()? failure,
    int? logoFailedId,
  }) => ClubFormState(
    status: status ?? this.status,
    clubId: clubId ?? this.clubId,
    club: club ?? this.club,
    draft: draft ?? this.draft,
    showErrors: showErrors ?? this.showErrors,
    failure: failure != null ? failure() : this.failure,
    logoFailedId: logoFailedId ?? this.logoFailedId,
  );
}
