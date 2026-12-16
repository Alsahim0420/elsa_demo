// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmergencyContactModel _$EmergencyContactModelFromJson(
  Map<String, dynamic> json,
) => EmergencyContactModel(
  name: json['name'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
);

Map<String, dynamic> _$EmergencyContactModelToJson(
  EmergencyContactModel instance,
) => <String, dynamic>{'name': instance.name, 'phone': instance.phone};

PersonalDataModel _$PersonalDataModelFromJson(Map<String, dynamic> json) =>
    PersonalDataModel(
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      country: json['country'] as String? ?? '',
      city: json['city'] as String? ?? '',
      birthDate: json['birth_date'] == null
          ? null
          : DateTime.parse(json['birth_date'] as String),
      sex: $enumDecodeNullable(_$SexEnumMap, json['sex']),
      level: $enumDecodeNullable(_$SportLevelEnumMap, json['level']),
      documentType: $enumDecodeNullable(
        _$DocumentTypeEnumMap,
        json['document_type'],
      ),
      documentNumber: json['document_number'] as String? ?? '',
      bloodType: $enumDecodeNullable(_$BloodTypeEnumMap, json['blood_type']),
      emergencyContact: json['emergency_contact'] == null
          ? const EmergencyContactModel()
          : EmergencyContactModel.fromJson(
              json['emergency_contact'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$PersonalDataModelToJson(PersonalDataModel instance) =>
    <String, dynamic>{
      'full_name': instance.fullName,
      'phone': instance.phone,
      'country': instance.country,
      'city': instance.city,
      'birth_date': instance.birthDate?.toIso8601String(),
      'sex': _$SexEnumMap[instance.sex],
      'level': _$SportLevelEnumMap[instance.level],
      'document_type': _$DocumentTypeEnumMap[instance.documentType],
      'document_number': instance.documentNumber,
      'blood_type': _$BloodTypeEnumMap[instance.bloodType],
      'emergency_contact': instance.emergencyContact.toJson(),
    };

const _$SexEnumMap = {Sex.male: 'male', Sex.female: 'female'};

const _$SportLevelEnumMap = {
  SportLevel.beginner: 'beginner',
  SportLevel.intermediate: 'intermediate',
  SportLevel.advanced: 'advanced',
};

const _$DocumentTypeEnumMap = {
  DocumentType.citizenId: 'citizenId',
  DocumentType.foreignerId: 'foreignerId',
  DocumentType.identityCard: 'identityCard',
  DocumentType.passport: 'passport',
};

const _$BloodTypeEnumMap = {
  BloodType.oPositive: 'oPositive',
  BloodType.oNegative: 'oNegative',
  BloodType.aPositive: 'aPositive',
  BloodType.aNegative: 'aNegative',
  BloodType.bPositive: 'bPositive',
  BloodType.bNegative: 'bNegative',
  BloodType.abPositive: 'abPositive',
  BloodType.abNegative: 'abNegative',
};

BodyMetricsModel _$BodyMetricsModelFromJson(Map<String, dynamic> json) =>
    BodyMetricsModel(
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      targetWeightKg: (json['target_weight_kg'] as num?)?.toDouble(),
      heightCm: (json['height_cm'] as num?)?.toInt(),
      bodyType: $enumDecodeNullable(_$BodyTypeEnumMap, json['body_type']),
      diet: $enumDecodeNullable(_$DietEnumMap, json['diet']),
    );

Map<String, dynamic> _$BodyMetricsModelToJson(BodyMetricsModel instance) =>
    <String, dynamic>{
      'weight_kg': instance.weightKg,
      'target_weight_kg': instance.targetWeightKg,
      'height_cm': instance.heightCm,
      'body_type': _$BodyTypeEnumMap[instance.bodyType],
      'diet': _$DietEnumMap[instance.diet],
    };

const _$BodyTypeEnumMap = {
  BodyType.ectomorph: 'ectomorph',
  BodyType.mesomorph: 'mesomorph',
  BodyType.endomorph: 'endomorph',
};

const _$DietEnumMap = {
  Diet.regular: 'regular',
  Diet.vegetarian: 'vegetarian',
  Diet.vegan: 'vegan',
  Diet.keto: 'keto',
  Diet.paleo: 'paleo',
  Diet.glutenFree: 'glutenFree',
};

PreferencesModel _$PreferencesModelFromJson(Map<String, dynamic> json) =>
    PreferencesModel(
      distanceUnit:
          $enumDecodeNullable(_$DistanceUnitEnumMap, json['distance_unit']) ??
          DistanceUnit.km,
      mainSport:
          $enumDecodeNullable(_$ProfileSportEnumMap, json['main_sport']) ??
          ProfileSport.cycling,
      notifyEvents: json['notify_events'] as bool? ?? true,
      notifyClubs: json['notify_clubs'] as bool? ?? true,
      notifyTrainingReminders:
          json['notify_training_reminders'] as bool? ?? true,
      notifySocial: json['notify_social'] as bool? ?? true,
      notifyChallenges: json['notify_challenges'] as bool? ?? true,
      notifyCoach: json['notify_coach'] as bool? ?? true,
      quietHoursEnabled: json['quiet_hours_enabled'] as bool? ?? false,
      quietHoursStart: (json['quiet_hours_start'] as num?)?.toInt() ?? 22 * 60,
      quietHoursEnd: (json['quiet_hours_end'] as num?)?.toInt() ?? 7 * 60,
    );

Map<String, dynamic> _$PreferencesModelToJson(PreferencesModel instance) =>
    <String, dynamic>{
      'distance_unit': _$DistanceUnitEnumMap[instance.distanceUnit]!,
      'main_sport': _$ProfileSportEnumMap[instance.mainSport]!,
      'notify_events': instance.notifyEvents,
      'notify_clubs': instance.notifyClubs,
      'notify_training_reminders': instance.notifyTrainingReminders,
      'notify_social': instance.notifySocial,
      'notify_challenges': instance.notifyChallenges,
      'notify_coach': instance.notifyCoach,
      'quiet_hours_enabled': instance.quietHoursEnabled,
      'quiet_hours_start': instance.quietHoursStart,
      'quiet_hours_end': instance.quietHoursEnd,
    };

const _$DistanceUnitEnumMap = {
  DistanceUnit.km: 'km',
  DistanceUnit.miles: 'miles',
};

const _$ProfileSportEnumMap = {
  ProfileSport.cycling: 'cycling',
  ProfileSport.running: 'running',
  ProfileSport.swimming: 'swimming',
};

PrivacyModel _$PrivacyModelFromJson(Map<String, dynamic> json) => PrivacyModel(
  profile:
      $enumDecodeNullable(_$ProfileVisibilityEnumMap, json['profile']) ??
      ProfileVisibility.public,
  activities:
      $enumDecodeNullable(_$ActivityVisibilityEnumMap, json['activities']) ??
      ActivityVisibility.everyone,
  mapPrivacyZone: json['map_privacy_zone'] as bool? ?? false,
);

Map<String, dynamic> _$PrivacyModelToJson(PrivacyModel instance) =>
    <String, dynamic>{
      'profile': _$ProfileVisibilityEnumMap[instance.profile]!,
      'activities': _$ActivityVisibilityEnumMap[instance.activities]!,
      'map_privacy_zone': instance.mapPrivacyZone,
    };

const _$ProfileVisibilityEnumMap = {
  ProfileVisibility.public: 'public',
  ProfileVisibility.followers: 'followers',
};

const _$ActivityVisibilityEnumMap = {
  ActivityVisibility.everyone: 'everyone',
  ActivityVisibility.followers: 'followers',
  ActivityVisibility.onlyMe: 'onlyMe',
};

DayAvailabilityModel _$DayAvailabilityModelFromJson(
  Map<String, dynamic> json,
) => DayAvailabilityModel(
  slots:
      (json['slots'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$DaySlotEnumMap, e))
          .toList() ??
      const [],
  maxHours: (json['max_hours'] as num?)?.toDouble(),
);

Map<String, dynamic> _$DayAvailabilityModelToJson(
  DayAvailabilityModel instance,
) => <String, dynamic>{
  'slots': instance.slots.map((e) => _$DaySlotEnumMap[e]!).toList(),
  'max_hours': instance.maxHours,
};

const _$DaySlotEnumMap = {
  DaySlot.morning: 'morning',
  DaySlot.afternoon: 'afternoon',
  DaySlot.night: 'night',
};

ZoneRangeModel _$ZoneRangeModelFromJson(Map<String, dynamic> json) =>
    ZoneRangeModel(
      from: (json['from'] as num?)?.toInt(),
      to: (json['to'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ZoneRangeModelToJson(ZoneRangeModel instance) =>
    <String, dynamic>{'from': instance.from, 'to': instance.to};

ZoneSetModel _$ZoneSetModelFromJson(Map<String, dynamic> json) => ZoneSetModel(
  sport: $enumDecode(_$ProfileSportEnumMap, json['sport']),
  metric: $enumDecode(_$ZoneMetricEnumMap, json['metric']),
  threshold: (json['threshold'] as num).toInt(),
  estimatedThreshold: (json['estimated_threshold'] as num).toInt(),
  zones: (json['zones'] as List<dynamic>)
      .map((e) => ZoneRangeModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  source: $enumDecode(_$ZoneSourceEnumMap, json['source']),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ZoneSetModelToJson(ZoneSetModel instance) =>
    <String, dynamic>{
      'sport': _$ProfileSportEnumMap[instance.sport]!,
      'metric': _$ZoneMetricEnumMap[instance.metric]!,
      'threshold': instance.threshold,
      'estimated_threshold': instance.estimatedThreshold,
      'zones': instance.zones.map((e) => e.toJson()).toList(),
      'source': _$ZoneSourceEnumMap[instance.source]!,
      'updated_at': instance.updatedAt.toIso8601String(),
    };

const _$ZoneMetricEnumMap = {
  ZoneMetric.power: 'power',
  ZoneMetric.heartRate: 'heartRate',
};

const _$ZoneSourceEnumMap = {
  ZoneSource.estimated: 'estimated',
  ZoneSource.custom: 'custom',
};

ProfileModel _$ProfileModelFromJson(Map<String, dynamic> json) => ProfileModel(
  userId: json['user_id'] as String,
  personal: json['personal'] == null
      ? const PersonalDataModel()
      : PersonalDataModel.fromJson(json['personal'] as Map<String, dynamic>),
  body: json['body'] == null
      ? const BodyMetricsModel()
      : BodyMetricsModel.fromJson(json['body'] as Map<String, dynamic>),
  preferences: json['preferences'] == null
      ? const PreferencesModel()
      : PreferencesModel.fromJson(json['preferences'] as Map<String, dynamic>),
  privacy: json['privacy'] == null
      ? const PrivacyModel()
      : PrivacyModel.fromJson(json['privacy'] as Map<String, dynamic>),
  availability:
      (json['availability'] as List<dynamic>?)
          ?.map((e) => DayAvailabilityModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  zones:
      (json['zones'] as List<dynamic>?)
          ?.map((e) => ZoneSetModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  photoUrl: json['photo_url'] as String?,
);

Map<String, dynamic> _$ProfileModelToJson(ProfileModel instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'personal': instance.personal.toJson(),
      'body': instance.body.toJson(),
      'preferences': instance.preferences.toJson(),
      'privacy': instance.privacy.toJson(),
      'availability': instance.availability.map((e) => e.toJson()).toList(),
      'zones': instance.zones.map((e) => e.toJson()).toList(),
      'photo_url': instance.photoUrl,
    };
