import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/profile.dart';

part 'profile_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class EmergencyContactModel {
  const EmergencyContactModel({this.name = '', this.phone = ''});

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) =>
      _$EmergencyContactModelFromJson(json);

  factory EmergencyContactModel.fromEntity(EmergencyContact e) =>
      EmergencyContactModel(name: e.name, phone: e.phone);

  final String name;
  final String phone;

  Map<String, dynamic> toJson() => _$EmergencyContactModelToJson(this);

  EmergencyContact toEntity() => EmergencyContact(name: name, phone: phone);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PersonalDataModel {
  const PersonalDataModel({
    this.fullName = '',
    this.phone = '',
    this.country = '',
    this.city = '',
    this.birthDate,
    this.sex,
    this.level,
    this.documentType,
    this.documentNumber = '',
    this.bloodType,
    this.emergencyContact = const EmergencyContactModel(),
  });

  factory PersonalDataModel.fromJson(Map<String, dynamic> json) =>
      _$PersonalDataModelFromJson(json);

  factory PersonalDataModel.fromEntity(PersonalData p) => PersonalDataModel(
    fullName: p.fullName,
    phone: p.phone,
    country: p.country,
    city: p.city,
    birthDate: p.birthDate,
    sex: p.sex,
    level: p.level,
    documentType: p.documentType,
    documentNumber: p.documentNumber,
    bloodType: p.bloodType,
    emergencyContact: EmergencyContactModel.fromEntity(p.emergencyContact),
  );

  final String fullName;
  final String phone;
  final String country;
  final String city;
  final DateTime? birthDate;
  final Sex? sex;
  final SportLevel? level;
  final DocumentType? documentType;
  final String documentNumber;
  final BloodType? bloodType;
  final EmergencyContactModel emergencyContact;

  Map<String, dynamic> toJson() => _$PersonalDataModelToJson(this);

  PersonalData toEntity() => PersonalData(
    fullName: fullName,
    phone: phone,
    country: country,
    city: city,
    birthDate: birthDate,
    sex: sex,
    level: level,
    documentType: documentType,
    documentNumber: documentNumber,
    bloodType: bloodType,
    emergencyContact: emergencyContact.toEntity(),
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class BodyMetricsModel {
  const BodyMetricsModel({
    this.weightKg,
    this.targetWeightKg,
    this.heightCm,
    this.bodyType,
    this.diet,
  });

  factory BodyMetricsModel.fromJson(Map<String, dynamic> json) =>
      _$BodyMetricsModelFromJson(json);

  factory BodyMetricsModel.fromEntity(BodyMetrics b) => BodyMetricsModel(
    weightKg: b.weightKg,
    targetWeightKg: b.targetWeightKg,
    heightCm: b.heightCm,
    bodyType: b.bodyType,
    diet: b.diet,
  );

  final double? weightKg;
  final double? targetWeightKg;
  final int? heightCm;
  final BodyType? bodyType;
  final Diet? diet;

  Map<String, dynamic> toJson() => _$BodyMetricsModelToJson(this);

  BodyMetrics toEntity() => BodyMetrics(
    weightKg: weightKg,
    targetWeightKg: targetWeightKg,
    heightCm: heightCm,
    bodyType: bodyType,
    diet: diet,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PreferencesModel {
  const PreferencesModel({
    this.distanceUnit = DistanceUnit.km,
    this.mainSport = ProfileSport.cycling,
    this.notifyEvents = true,
    this.notifyClubs = true,
    this.notifyTrainingReminders = true,
    this.notifySocial = true,
    this.notifyChallenges = true,
    this.notifyCoach = true,
    this.quietHoursEnabled = false,
    this.quietHoursStart = 22 * 60,
    this.quietHoursEnd = 7 * 60,
  });

  factory PreferencesModel.fromJson(Map<String, dynamic> json) =>
      _$PreferencesModelFromJson(json);

  factory PreferencesModel.fromEntity(ProfilePreferences p) => PreferencesModel(
    distanceUnit: p.distanceUnit,
    mainSport: p.mainSport,
    notifyEvents: p.notifications.events,
    notifyClubs: p.notifications.clubs,
    notifyTrainingReminders: p.notifications.trainingReminders,
    notifySocial: p.notifications.social,
    notifyChallenges: p.notifications.challenges,
    notifyCoach: p.notifications.coach,
    quietHoursEnabled: p.notifications.quietHours.enabled,
    quietHoursStart: p.notifications.quietHours.start,
    quietHoursEnd: p.notifications.quietHours.end,
  );

  final DistanceUnit distanceUnit;
  final ProfileSport mainSport;
  final bool notifyEvents;
  final bool notifyClubs;
  final bool notifyTrainingReminders;
  final bool notifySocial;
  final bool notifyChallenges;
  final bool notifyCoach;
  final bool quietHoursEnabled;

  /// Minutos desde la medianoche.
  final int quietHoursStart;
  final int quietHoursEnd;

  Map<String, dynamic> toJson() => _$PreferencesModelToJson(this);

  ProfilePreferences toEntity() => ProfilePreferences(
    distanceUnit: distanceUnit,
    mainSport: mainSport,
    notifications: NotificationPrefs(
      events: notifyEvents,
      clubs: notifyClubs,
      trainingReminders: notifyTrainingReminders,
      social: notifySocial,
      challenges: notifyChallenges,
      coach: notifyCoach,
      quietHours: QuietHours(
        enabled: quietHoursEnabled,
        start: quietHoursStart,
        end: quietHoursEnd,
      ),
    ),
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PrivacyModel {
  const PrivacyModel({
    this.profile = ProfileVisibility.public,
    this.activities = ActivityVisibility.everyone,
    this.mapPrivacyZone = false,
  });

  factory PrivacyModel.fromJson(Map<String, dynamic> json) =>
      _$PrivacyModelFromJson(json);

  factory PrivacyModel.fromEntity(PrivacySettings p) => PrivacyModel(
    profile: p.profile,
    activities: p.activities,
    mapPrivacyZone: p.mapPrivacyZone,
  );

  final ProfileVisibility profile;
  final ActivityVisibility activities;
  final bool mapPrivacyZone;

  Map<String, dynamic> toJson() => _$PrivacyModelToJson(this);

  PrivacySettings toEntity() => PrivacySettings(
    profile: profile,
    activities: activities,
    mapPrivacyZone: mapPrivacyZone,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class DayAvailabilityModel {
  const DayAvailabilityModel({this.slots = const [], this.maxHours});

  factory DayAvailabilityModel.fromJson(Map<String, dynamic> json) =>
      _$DayAvailabilityModelFromJson(json);

  factory DayAvailabilityModel.fromEntity(DayAvailability d) =>
      DayAvailabilityModel(
        slots: [
          for (final s in DaySlot.values)
            if (d.slots.contains(s)) s,
        ],
        maxHours: d.maxHours,
      );

  final List<DaySlot> slots;
  final double? maxHours;

  Map<String, dynamic> toJson() => _$DayAvailabilityModelToJson(this);

  DayAvailability toEntity() =>
      DayAvailability(slots: slots.toSet(), maxHours: maxHours);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ZoneRangeModel {
  const ZoneRangeModel({this.from, this.to});

  factory ZoneRangeModel.fromJson(Map<String, dynamic> json) =>
      _$ZoneRangeModelFromJson(json);

  final int? from;
  final int? to;

  Map<String, dynamic> toJson() => _$ZoneRangeModelToJson(this);

  ZoneRange toEntity() => ZoneRange(from: from, to: to);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ZoneSetModel {
  const ZoneSetModel({
    required this.sport,
    required this.metric,
    required this.threshold,
    required this.estimatedThreshold,
    required this.zones,
    required this.source,
    required this.updatedAt,
  });

  factory ZoneSetModel.fromJson(Map<String, dynamic> json) =>
      _$ZoneSetModelFromJson(json);

  factory ZoneSetModel.fromEntity(ZoneSet z) => ZoneSetModel(
    sport: z.sport,
    metric: z.metric,
    threshold: z.threshold,
    estimatedThreshold: z.estimatedThreshold,
    zones: [for (final r in z.zones) ZoneRangeModel(from: r.from, to: r.to)],
    source: z.source,
    updatedAt: z.updatedAt,
  );

  final ProfileSport sport;
  final ZoneMetric metric;
  final int threshold;
  final int estimatedThreshold;
  final List<ZoneRangeModel> zones;
  final ZoneSource source;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => _$ZoneSetModelToJson(this);

  ZoneSet toEntity() => ZoneSet(
    sport: sport,
    metric: metric,
    threshold: threshold,
    estimatedThreshold: estimatedThreshold,
    zones: [for (final r in zones) r.toEntity()],
    source: source,
    updatedAt: updatedAt,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ProfileModel {
  const ProfileModel({
    required this.userId,
    this.personal = const PersonalDataModel(),
    this.body = const BodyMetricsModel(),
    this.preferences = const PreferencesModel(),
    this.privacy = const PrivacyModel(),
    this.availability = const [],
    this.zones = const [],
    this.photoUrl,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileModelFromJson(json);

  factory ProfileModel.fromEntity(Profile p) => ProfileModel(
    userId: p.userId,
    personal: PersonalDataModel.fromEntity(p.personal),
    body: BodyMetricsModel.fromEntity(p.body),
    preferences: PreferencesModel.fromEntity(p.preferences),
    privacy: PrivacyModel.fromEntity(p.privacy),
    availability: [
      for (final d in p.availability.days) DayAvailabilityModel.fromEntity(d),
    ],
    zones: [for (final z in p.zones.sets) ZoneSetModel.fromEntity(z)],
    photoUrl: p.photoUrl,
  );

  final String userId;
  final PersonalDataModel personal;
  final BodyMetricsModel body;
  final PreferencesModel preferences;
  final PrivacyModel privacy;

  /// Siete días (lunes a domingo); vacío = todo en blanco.
  final List<DayAvailabilityModel> availability;
  final List<ZoneSetModel> zones;
  final String? photoUrl;

  Map<String, dynamic> toJson() => _$ProfileModelToJson(this);

  Profile toEntity() => Profile(
    userId: userId,
    personal: personal.toEntity(),
    body: body.toEntity(),
    preferences: preferences.toEntity(),
    privacy: privacy.toEntity(),
    availability: availability.length == 7
        ? WeeklyAvailability([for (final d in availability) d.toEntity()])
        : const WeeklyAvailability(),
    zones: TrainingZones([for (final z in zones) z.toEntity()]),
    photoUrl: photoUrl,
  );
}
