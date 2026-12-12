part of 'club_content_form_bloc.dart';

sealed class ClubContentFormEvent {
  const ClubContentFormEvent();
}

final class ClubContentFormStarted extends ClubContentFormEvent {
  const ClubContentFormStarted(this.kind, this.clubId);
  final ClubContentKind kind;
  final String clubId;
}

/// Cualquier campo.
final class ClubContentFieldsChanged extends ClubContentFormEvent {
  const ClubContentFieldsChanged(this.fields);
  final ClubContentFields fields;
}

/// Elegir la foto o la ruta.
final class ClubContentMediaRequested extends ClubContentFormEvent {
  const ClubContentMediaRequested();
}

final class ClubContentFormSubmitted extends ClubContentFormEvent {
  const ClubContentFormSubmitted();
}
