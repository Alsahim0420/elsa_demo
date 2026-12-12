part of 'club_form_bloc.dart';

sealed class ClubFormEvent {
  const ClubFormEvent();
}

/// Abrir (o «Reintentar»): con [clubId] edita ese club.
final class ClubFormStarted extends ClubFormEvent {
  const ClubFormStarted(this.clubId);
  final String? clubId;
}

/// Cualquier campo.
final class ClubFormChanged extends ClubFormEvent {
  const ClubFormChanged(this.draft);
  final ClubDraft draft;
}

final class ClubFormLogoRequested extends ClubFormEvent {
  const ClubFormLogoRequested();
}

final class ClubFormSubmitted extends ClubFormEvent {
  const ClubFormSubmitted();
}
