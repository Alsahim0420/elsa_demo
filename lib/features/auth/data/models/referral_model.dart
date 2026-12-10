import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/referral.dart';

part 'referral_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class ReferralModel {
  const ReferralModel({required this.code, required this.inviterName});

  factory ReferralModel.fromJson(Map<String, dynamic> json) =>
      _$ReferralModelFromJson(json);

  final String code;
  final String inviterName;

  Map<String, dynamic> toJson() => _$ReferralModelToJson(this);

  Referral toEntity() => Referral(code: code, inviterName: inviterName);
}
