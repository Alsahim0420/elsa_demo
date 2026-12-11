part of 'zones_bloc.dart';

final class ZonesState {
  const ZonesState({
    required this.today,
    this.status = ProfileFormStatus.loading,
    this.all = const TrainingZones(),
    this.sport = ProfileSport.cycling,
    this.metric = ZoneMetric.power,
    this.editing = false,
    this.thresholdText = '',
    this.endTexts = const [],
    this.showErrors = false,
    this.saveFailedId = 0,
    this.resetId = 0,
  });

  /// Para el aviso de 90 días.
  final DateTime today;
  final ProfileFormStatus status;

  /// Todas las zonas guardadas del perfil.
  final TrainingZones all;
  final ProfileSport sport;
  final ZoneMetric metric;
  final bool editing;
  final String thresholdText;

  /// Final de cada zona menos la última, tal como se escribió.
  final List<String> endTexts;
  final bool showErrors;
  final int saveFailedId;

  /// Sube con cada «Restablecer» (aviso «Zonas restablecidas»).
  final int resetId;

  bool get isSaving => status == ProfileFormStatus.saving;

  /// Las zonas guardadas del deporte y la métrica elegidos.
  ZoneSet? get set => all.of(sport, metric);

  /// «Sin zonas para este deporte todavía».
  bool get hasSport => all.hasSport(sport);

  /// «Revisa tus zonas»: propias de hace más de 90 días.
  bool get needsReview => set?.needsReview(today) ?? false;

  /// Las zonas que se ven: las guardadas o, al editar, las que salen de lo
  /// escrito (cada zona empieza justo después del final de la anterior).
  List<ZoneRange> get zones {
    final saved = set?.zones ?? const <ZoneRange>[];
    if (!editing || saved.isEmpty) return saved;
    var zones = saved;
    for (var i = 0; i < endTexts.length && i < saved.length - 1; i++) {
      final v = int.tryParse(endTexts[i].trim());
      if (v != null) zones = ZoneCalculator.withEnd(zones, i, v);
    }
    return zones;
  }

  bool get isDirty {
    final s = set;
    if (!editing || s == null) return false;
    if (thresholdText.trim() != '${s.threshold}') return true;
    final z = zones;
    for (var i = 0; i < z.length; i++) {
      if (z[i] != s.zones[i]) return true;
    }
    return false;
  }

  ProfileError? get thresholdError =>
      showErrors ? ProfileValidators.threshold(thresholdText, metric) : null;

  /// Error de un final escrito (vacío o sin números).
  ProfileError? endError(int index) {
    if (!showErrors) return null;
    final text = endTexts[index].trim();
    if (text.isEmpty) return ProfileError.required;
    if (int.tryParse(text) == null) return ProfileError.zoneEnds;
    final z = zonesError;
    return z != null && (z.$2 == index || z.$2 == index + 1) ? z.$1 : null;
  }

  (ProfileError, int)? get zonesError => ProfileValidators.zones(zones);

  bool get isValid =>
      ProfileValidators.threshold(thresholdText, metric) == null &&
      endTexts.every((t) => int.tryParse(t.trim()) != null) &&
      zonesError == null;

  ZonesState copyWith({
    ProfileFormStatus? status,
    TrainingZones? all,
    ProfileSport? sport,
    ZoneMetric? metric,
    bool? editing,
    String? thresholdText,
    List<String>? endTexts,
    bool? showErrors,
    int? saveFailedId,
    int? resetId,
  }) => ZonesState(
    today: today,
    status: status ?? this.status,
    all: all ?? this.all,
    sport: sport ?? this.sport,
    metric: metric ?? this.metric,
    editing: editing ?? this.editing,
    thresholdText: thresholdText ?? this.thresholdText,
    endTexts: endTexts ?? this.endTexts,
    showErrors: showErrors ?? this.showErrors,
    saveFailedId: saveFailedId ?? this.saveFailedId,
    resetId: resetId ?? this.resetId,
  );
}
