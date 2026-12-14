part of 'challenge_form_bloc.dart';

enum ChallengeField { description, range, goal }

enum ChallengeFormStatus { editing, saving, saved }

/// Lo escrito, tal cual.
final class ChallengeFields {
  const ChallengeFields({
    this.description = '',
    this.range = '',
    this.metric = ChallengeMetric.time,
    this.goal = '',
  });

  factory ChallengeFields.of(Challenge c) {
    String day(DateTime d) =>
        '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}/'
        '${d.year}';
    return ChallengeFields(
      description: c.description,
      range: '${day(c.start)} a ${day(c.end)}',
      metric: c.goal.metric,
      goal: '${c.goal.amount}',
    );
  }

  final String description;
  final String range;
  final ChallengeMetric metric;
  final String goal;

  ChallengeFields copyWith({
    String? description,
    String? range,
    ChallengeMetric? metric,
    String? goal,
  }) => ChallengeFields(
    description: description ?? this.description,
    range: range ?? this.range,
    metric: metric ?? this.metric,
    goal: goal ?? this.goal,
  );

  @override
  bool operator ==(Object other) =>
      other is ChallengeFields &&
      other.description == description &&
      other.range == range &&
      other.metric == metric &&
      other.goal == goal;

  @override
  int get hashCode => Object.hash(description, range, metric, goal);
}

final class ChallengeFormState {
  const ChallengeFormState({
    this.clubId = '',
    this.editing,
    this.locked = false,
    this.status = ChallengeFormStatus.editing,
    this.initial = const ChallengeFields(),
    this.fields = const ChallengeFields(),
    this.showErrors = false,
    this.errors = const {},
    this.failure,
  });

  final String clubId;
  final Challenge? editing;

  /// Ya empezó: la meta no se cambia.
  final bool locked;
  final ChallengeFormStatus status;
  final ChallengeFields initial;
  final ChallengeFields fields;
  final bool showErrors;
  final Map<ChallengeField, ChallengeFieldError> errors;
  final ChallengeFailure? failure;

  bool get dirty => status != ChallengeFormStatus.saved && fields != initial;

  ChallengeFormState copyWith({
    ChallengeFormStatus? status,
    ChallengeFields? fields,
    bool? showErrors,
    Map<ChallengeField, ChallengeFieldError>? errors,
    ChallengeFailure? Function()? failure,
  }) => ChallengeFormState(
    clubId: clubId,
    editing: editing,
    locked: locked,
    status: status ?? this.status,
    initial: initial,
    fields: fields ?? this.fields,
    showErrors: showErrors ?? this.showErrors,
    errors: errors ?? this.errors,
    failure: failure != null ? failure() : this.failure,
  );
}
