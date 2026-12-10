/// Pasos de la tarjeta «Primeros pasos», en orden.
enum GettingStartedStep {
  completeProfile,
  syncDevices,
  aiTeam,
  seasonGoals,
  connectPeople,
  joinCommunities,
  nearbyEvents,
  nutrition,
}

/// Cómo se ve la tarjeta.
class GettingStartedPrefs {
  const GettingStartedPrefs({this.seen = false, this.hidden = false});

  /// Ya se mostró una vez: desde entonces aparece plegada.
  final bool seen;

  /// La persona la cerró: se retoma desde Mi Perfil.
  final bool hidden;

  GettingStartedPrefs copyWith({bool? seen, bool? hidden}) =>
      GettingStartedPrefs(
        seen: seen ?? this.seen,
        hidden: hidden ?? this.hidden,
      );
}
