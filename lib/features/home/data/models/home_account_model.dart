import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/home_header.dart';

part 'home_account_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class HomeAccountModel {
  const HomeAccountModel({
    required this.premiumPeriod,
    this.premiumDaysLeft = 0,
    this.unreadNotifications = 0,
  });

  factory HomeAccountModel.fromJson(Map<String, dynamic> json) =>
      _$HomeAccountModelFromJson(json);

  final PremiumPeriod premiumPeriod;
  final int premiumDaysLeft;
  final int unreadNotifications;

  Map<String, dynamic> toJson() => _$HomeAccountModelToJson(this);

  HomeAccount toEntity() => HomeAccount(
    premiumPeriod: premiumPeriod,
    premiumDaysLeft: premiumDaysLeft,
    unreadNotifications: unreadNotifications,
  );
}
