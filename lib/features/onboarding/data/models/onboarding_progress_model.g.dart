// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_progress_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingProgressModel _$OnboardingProgressModelFromJson(
  Map<String, dynamic> json,
) => OnboardingProgressModel(
  entryCompleted: json['entry_completed'] as bool? ?? false,
  pendingDestination: json['pending_destination'] as String?,
  integrations:
      (json['integrations'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          $enumDecode(_$IntegrationEnumMap, k),
          $enumDecode(_$ConnectionStatusEnumMap, e),
        ),
      ) ??
      const {},
  basicProfile: json['basic_profile'] == null
      ? const BasicProfileModel()
      : BasicProfileModel.fromJson(
          json['basic_profile'] as Map<String, dynamic>,
        ),
  gettingStartedSeen: json['getting_started_seen'] as bool? ?? false,
  gettingStartedHidden: json['getting_started_hidden'] as bool? ?? false,
  draft: json['draft'] == null
      ? null
      : TrainingDraftModel.fromJson(json['draft'] as Map<String, dynamic>),
  plan: json['plan'] == null
      ? null
      : TrainingPlanSummaryModel.fromJson(json['plan'] as Map<String, dynamic>),
);

Map<String, dynamic> _$OnboardingProgressModelToJson(
  OnboardingProgressModel instance,
) => <String, dynamic>{
  'entry_completed': instance.entryCompleted,
  'pending_destination': ?instance.pendingDestination,
  'integrations': instance.integrations.map(
    (k, e) => MapEntry(_$IntegrationEnumMap[k]!, _$ConnectionStatusEnumMap[e]!),
  ),
  'basic_profile': instance.basicProfile.toJson(),
  'getting_started_seen': instance.gettingStartedSeen,
  'getting_started_hidden': instance.gettingStartedHidden,
  'draft': ?instance.draft?.toJson(),
  'plan': ?instance.plan?.toJson(),
};

const _$ConnectionStatusEnumMap = {
  ConnectionStatus.disconnected: 'disconnected',
  ConnectionStatus.connected: 'connected',
  ConnectionStatus.denied: 'denied',
};

const _$IntegrationEnumMap = {
  Integration.garmin: 'garmin',
  Integration.strava: 'strava',
  Integration.polar: 'polar',
  Integration.wahoo: 'wahoo',
  Integration.hammerhead: 'hammerhead',
  Integration.appleHealth: 'appleHealth',
};
