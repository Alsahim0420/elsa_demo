import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/basic_profile.dart';

part 'basic_profile_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class BasicProfileModel {
  const BasicProfileModel({
    this.birthDate,
    this.sex,
    this.weightKg,
    this.heightCm,
    this.level,
  });

  factory BasicProfileModel.fromJson(Map<String, dynamic> json) =>
      _$BasicProfileModelFromJson(json);

  factory BasicProfileModel.fromEntity(BasicProfile p) => BasicProfileModel(
    birthDate: p.birthDate,
    sex: p.sex,
    weightKg: p.weightKg,
    heightCm: p.heightCm,
    level: p.level,
  );

  final DateTime? birthDate;
  final Sex? sex;
  final double? weightKg;
  final int? heightCm;
  final SportLevel? level;

  Map<String, dynamic> toJson() => _$BasicProfileModelToJson(this);

  BasicProfile toEntity() => BasicProfile(
    birthDate: birthDate,
    sex: sex,
    weightKg: weightKg,
    heightCm: heightCm,
    level: level,
  );
}
