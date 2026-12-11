import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/profile_summary.dart';
import '../../domain/validators/profile_validators.dart';

/// Texto de cada error de validación del perfil.
String? profileErrorText(
  AppStrings s,
  ProfileError? e, {
  ZoneMetric metric = ZoneMetric.power,
}) => switch (e) {
  null => null,
  ProfileError.required => s.validationRequired,
  ProfileError.nameTooShort => s.errorNameTooShort,
  ProfileError.phoneInvalid => s.errorPhoneInvalid,
  ProfileError.dateInvalid => s.validationDateInvalid,
  ProfileError.tooYoung => s.validationTooYoung(ProfileValidators.minAge),
  ProfileError.tooOld => s.errorTooOld(ProfileValidators.maxAge),
  ProfileError.weightRange => s.validationWeightRange(
    ProfileValidators.minWeightKg.round(),
    ProfileValidators.maxWeightKg.round(),
  ),
  ProfileError.heightRange => s.validationHeightRange(
    ProfileValidators.minHeightCm,
    ProfileValidators.maxHeightCm,
  ),
  ProfileError.documentInvalid => s.errorDocumentInvalid,
  ProfileError.contactIncomplete => s.errorContactIncomplete,
  ProfileError.hoursMax => s.errorHoursMax,
  ProfileError.hoursInvalid => s.errorHoursInvalid,
  ProfileError.thresholdRange => s.errorThresholdRange(
    ProfileValidators.thresholdRange[metric]!.$1,
    ProfileValidators.thresholdRange[metric]!.$2,
    zoneUnit(s, metric),
  ),
  ProfileError.zoneOrder => s.errorZoneOrder,
  ProfileError.zoneGap => s.errorZoneGap,
  ProfileError.zoneOverlap => s.errorZoneOverlap,
  ProfileError.zoneEnds => s.errorZoneEnds,
};

Map<T, String> _zip<T>(List<T> values, List<String> labels) => {
  for (var i = 0; i < values.length; i++) values[i]: labels[i],
};

Map<Sex, String> sexOptions(AppStrings s) => {
  Sex.female: s.sexFemale,
  Sex.male: s.sexMale,
};

Map<SportLevel, String> levelOptions(AppStrings s) => {
  SportLevel.beginner: s.levelBeginner,
  SportLevel.intermediate: s.levelIntermediate,
  SportLevel.advanced: s.levelAdvanced,
};

Map<DocumentType, String> documentTypeOptions(AppStrings s) =>
    _zip(DocumentType.values, s.documentTypes);

Map<BloodType, String> bloodTypeOptions(AppStrings s) =>
    _zip(BloodType.values, s.bloodTypes);

Map<String, String> countryOptions(AppStrings s, String current) => {
  for (final c in s.countries) c: c,
  if (current.isNotEmpty && !s.countries.contains(current)) current: current,
};

Map<BodyType, String> bodyTypeOptions(AppStrings s) =>
    _zip(BodyType.values, s.bodyTypes);

Map<Diet, String> dietOptions(AppStrings s) => _zip(Diet.values, s.diets);

Map<DistanceUnit, String> distanceUnitOptions(AppStrings s) =>
    _zip(DistanceUnit.values, s.distanceUnits);

Map<ProfileSport, String> sportOptions(AppStrings s) =>
    _zip(ProfileSport.values, s.zonesSports);

Map<StatsPeriod, String> statsPeriodOptions(AppStrings s) =>
    _zip(StatsPeriod.values, s.profileStatsPeriods);

Map<StatsSport, String> statsSportOptions(AppStrings s) => {
  StatsSport.all: s.profileStatsAll,
  StatsSport.cycling: s.sportCycling,
  StatsSport.running: s.sportRunning,
};

Map<ProfileVisibility, String> profileVisibilityOptions(AppStrings s) =>
    _zip(ProfileVisibility.values, s.privacyProfileOptions);

Map<ActivityVisibility, String> activityVisibilityOptions(AppStrings s) =>
    _zip(ActivityVisibility.values, s.privacyActivityOptions);

String slotLabel(AppStrings s, DaySlot slot) => switch (slot) {
  DaySlot.morning => s.slotMorning,
  DaySlot.afternoon => s.slotAfternoon,
  DaySlot.night => s.slotNight,
};

String levelLabel(AppStrings s, SportLevel level) => levelOptions(s)[level]!;

String clubRoleLabel(AppStrings s, ClubRole role) => switch (role) {
  ClubRole.member => s.profileClubMember,
  ClubRole.admin => s.profileClubAdmin,
};

String zoneUnit(AppStrings s, ZoneMetric metric) => switch (metric) {
  ZoneMetric.power => s.unitWatts,
  ZoneMetric.heartRate => s.unitBpm,
};

/// «Zona 1 · recuperación activa».
String zoneTitle(AppStrings s, ZoneMetric metric, int index) {
  final names = switch (metric) {
    ZoneMetric.power => s.powerZoneNames,
    ZoneMetric.heartRate => s.heartRateZoneNames,
  };
  return s.profileZoneName(
    index + 1,
    index < names.length ? names[index] : names.last,
  );
}

/// «Menos de 132 W», «132 a 180 W» o «Más de 288 W».
String zoneRangeText(AppStrings s, ZoneMetric metric, ZoneRange z) {
  final unit = zoneUnit(s, metric);
  final from = z.from, to = z.to;
  if (from == null && to != null) return s.zoneBelow(to + 1, unit);
  if (to == null && from != null) return s.zoneAbove(from - 1, unit);
  return s.zoneBetween(from ?? 0, to ?? 0, unit);
}

/// «Umbral de referencia: FTP 240 W».
String thresholdText(AppStrings s, ZoneSet set) => switch (set.metric) {
  ZoneMetric.power => s.zonesThresholdPower(set.threshold),
  ZoneMetric.heartRate => s.zonesThresholdHeartRate(set.threshold),
};
