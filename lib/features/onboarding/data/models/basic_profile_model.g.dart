// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'basic_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BasicProfileModel _$BasicProfileModelFromJson(Map<String, dynamic> json) =>
    BasicProfileModel(
      birthDate: json['birth_date'] == null
          ? null
          : DateTime.parse(json['birth_date'] as String),
      sex: $enumDecodeNullable(_$SexEnumMap, json['sex']),
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      heightCm: (json['height_cm'] as num?)?.toInt(),
      level: $enumDecodeNullable(_$SportLevelEnumMap, json['level']),
    );

Map<String, dynamic> _$BasicProfileModelToJson(BasicProfileModel instance) =>
    <String, dynamic>{
      'birth_date': ?instance.birthDate?.toIso8601String(),
      'sex': ?_$SexEnumMap[instance.sex],
      'weight_kg': ?instance.weightKg,
      'height_cm': ?instance.heightCm,
      'level': ?_$SportLevelEnumMap[instance.level],
    };

const _$SexEnumMap = {Sex.male: 'male', Sex.female: 'female'};

const _$SportLevelEnumMap = {
  SportLevel.beginner: 'beginner',
  SportLevel.intermediate: 'intermediate',
  SportLevel.advanced: 'advanced',
};
