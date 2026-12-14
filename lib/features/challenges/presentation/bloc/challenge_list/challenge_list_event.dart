part of 'challenge_list_bloc.dart';

sealed class ChallengeListEvent {
  const ChallengeListEvent();
}

/// Abrir, o «Reintentar».
final class ChallengeListStarted extends ChallengeListEvent {
  const ChallengeListStarted();
}

/// Deslizar para refrescar: deja a la vista lo que hay.
final class ChallengeListRefreshed extends ChallengeListEvent {
  const ChallengeListRefreshed();
}

/// Un chip, «Aplicar» o «Limpiar filtros».
final class ChallengeFilterChanged extends ChallengeListEvent {
  const ChallengeFilterChanged(this.filter);
  final ChallengeFilter filter;
}

final class ChallengeMoreRequested extends ChallengeListEvent {
  const ChallengeMoreRequested();
}

final class _ChallengeListChanged extends ChallengeListEvent {
  const _ChallengeListChanged(this.challenge);
  final Challenge challenge;
}
