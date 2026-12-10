// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_account_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeAccountModel _$HomeAccountModelFromJson(Map<String, dynamic> json) =>
    HomeAccountModel(
      premiumPeriod: $enumDecode(
        _$PremiumPeriodEnumMap,
        json['premium_period'],
      ),
      premiumDaysLeft: (json['premium_days_left'] as num?)?.toInt() ?? 0,
      unreadNotifications: (json['unread_notifications'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$HomeAccountModelToJson(HomeAccountModel instance) =>
    <String, dynamic>{
      'premium_period': _$PremiumPeriodEnumMap[instance.premiumPeriod]!,
      'premium_days_left': instance.premiumDaysLeft,
      'unread_notifications': instance.unreadNotifications,
    };

const _$PremiumPeriodEnumMap = {
  PremiumPeriod.trial: 'trial',
  PremiumPeriod.active: 'active',
  PremiumPeriod.renewing: 'renewing',
};
