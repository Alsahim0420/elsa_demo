part of 'club_content_form_bloc.dart';

enum ClubContentKind { event, challenge, highlight }

enum ClubContentField { name, when, place, description, goal, media }

enum ClubContentFormStatus { editing, saving, saved }

/// Lo escrito, tal cual. [description] es también el texto del destacado.
final class ClubContentFields {
  const ClubContentFields({
    this.name = '',
    this.when = '',
    this.place = '',
    this.description = '',
    this.goal = '',
    this.metric = ClubChallengeMetric.time,
    this.highlight = ClubHighlightKind.text,
    this.pinned = false,
    this.mediaUrl,
  });

  final String name;
  final String when;
  final String place;
  final String description;
  final String goal;
  final ClubChallengeMetric metric;
  final ClubHighlightKind highlight;
  final bool pinned;
  final String? mediaUrl;

  bool get isBlank =>
      '$name$when$place$description$goal'.trim().isEmpty && mediaUrl == null;

  ClubContentFields copyWith({
    String? name,
    String? when,
    String? place,
    String? description,
    String? goal,
    ClubChallengeMetric? metric,
    ClubHighlightKind? highlight,
    bool? pinned,
    String? mediaUrl,
  }) => ClubContentFields(
    name: name ?? this.name,
    when: when ?? this.when,
    place: place ?? this.place,
    description: description ?? this.description,
    goal: goal ?? this.goal,
    metric: metric ?? this.metric,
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
    this.kind = ClubContentKind.event,
    this.clubId = '',
    this.status = ClubContentFormStatus.editing,
    this.fields = const ClubContentFields(),
    this.showErrors = false,
    this.errors = const {},
    this.failure,
    this.mediaFailedId = 0,
  });

  final ClubContentKind kind;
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
    kind: kind,
    clubId: clubId,
    status: status ?? this.status,
    fields: fields ?? this.fields,
    showErrors: showErrors ?? this.showErrors,
    errors: errors ?? this.errors,
    failure: failure != null ? failure() : this.failure,
    mediaFailedId: mediaFailedId ?? this.mediaFailedId,
  );
}
