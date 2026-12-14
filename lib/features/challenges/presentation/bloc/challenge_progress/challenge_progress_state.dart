part of 'challenge_progress_bloc.dart';

final class ChallengeProgressState {
  const ChallengeProgressState({this.celebrating});

  /// Reto cumplido que se está celebrando.
  final Challenge? celebrating;

  ChallengeProgressState copyWith({Challenge? Function()? celebrating}) =>
      ChallengeProgressState(
        celebrating: celebrating != null ? celebrating() : this.celebrating,
      );
}
