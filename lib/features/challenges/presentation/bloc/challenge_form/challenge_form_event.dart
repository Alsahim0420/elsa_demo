part of 'challenge_form_bloc.dart';

sealed class ChallengeFormEvent {
  const ChallengeFormEvent();
}

final class ChallengeFormStarted extends ChallengeFormEvent {
  const ChallengeFormStarted(this.clubId, {this.editing});
  final String clubId;

  /// `null`: crear.
  final Challenge? editing;
}

/// Cualquier campo.
final class ChallengeFieldsChanged extends ChallengeFormEvent {
  const ChallengeFieldsChanged(this.fields);
  final ChallengeFields fields;
}

final class ChallengeFormSubmitted extends ChallengeFormEvent {
  const ChallengeFormSubmitted();
}
