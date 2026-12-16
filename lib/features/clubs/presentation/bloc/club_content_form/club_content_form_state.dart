part of 'club_content_form_bloc.dart';

enum ClubContentField { description, media }

enum ClubContentFormStatus { editing, saving, saved }

/// Lo escrito, tal cual. [description] es el texto del destacado.
final class ClubContentFields {
  const ClubContentFields({
    this.description = '',
    this.highlight = ClubHighlightKind.text,
    this.pinned = false,
    this.mediaUrl,
  });

  final String description;
  final ClubHighlightKind highlight;
  final bool pinned;
  final String? mediaUrl;

  bool get isBlank => description.trim().isEmpty && mediaUrl == null;

  ClubContentFields copyWith({
    String? description,
    ClubHighlightKind? highlight,
    bool? pinned,
    String? mediaUrl,
  }) => ClubContentFields(
    description: description ?? this.description,
    highlight: highlight ?? this.highlight,
    pinned: pinned ?? this.pinned,
    // Una foto no sirve como ruta: al cambiar de tipo se elige de nuevo.
    mediaUrl:
        mediaUrl ??
        (highlight == null || highlight == this.highlight
            ? this.mediaUrl
            : null),
  );
}

final class ClubContentFormState {
  const ClubContentFormState({
    this.clubId = '',
    this.status = ClubContentFormStatus.editing,
    this.fields = const ClubContentFields(),
    this.showErrors = false,
    this.errors = const {},
    this.failure,
    this.mediaFailedId = 0,
  });

  final String clubId;
  final ClubContentFormStatus status;
  final ClubContentFields fields;
  final bool showErrors;
  final Map<ClubContentField, ClubFieldError> errors;
  final ClubFailure? failure;

  /// Sube cada vez que elegir foto o ruta no está disponible.
  final int mediaFailedId;

  bool get dirty => status != ClubContentFormStatus.saved && !fields.isBlank;

  ClubContentFormState copyWith({
    ClubContentFormStatus? status,
    ClubContentFields? fields,
    bool? showErrors,
    Map<ClubContentField, ClubFieldError>? errors,
    ClubFailure? Function()? failure,
    int? mediaFailedId,
  }) => ClubContentFormState(
    clubId: clubId,
    status: status ?? this.status,
    fields: fields ?? this.fields,
    showErrors: showErrors ?? this.showErrors,
    errors: errors ?? this.errors,
    failure: failure != null ? failure() : this.failure,
    mediaFailedId: mediaFailedId ?? this.mediaFailedId,
  );
}
