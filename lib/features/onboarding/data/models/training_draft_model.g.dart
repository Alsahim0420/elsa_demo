// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_draft_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrainingDraftModel _$TrainingDraftModelFromJson(
  Map<String, dynamic> json,
) => TrainingDraftModel(
  step:
      $enumDecodeNullable(_$WizardStepEnumMap, json['step']) ?? WizardStep.goal,
  sport: $enumDecodeNullable(_$SportEnumMap, json['sport']) ?? Sport.cycling,
  intent: $enumDecodeNullable(_$TrainingIntentEnumMap, json['intent']),
  goalId: json['goal_id'] as String?,
  goalName: json['goal_name'] as String?,
  days:
      (json['days'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$WeekdayEnumMap, e))
          .toList() ??
      const [],
  warmUpMinutes: (json['warm_up_minutes'] as num?)?.toInt() ?? 15,
);

Map<String, dynamic> _$TrainingDraftModelToJson(TrainingDraftModel instance) =>
    <String, dynamic>{
      'step': _$WizardStepEnumMap[instance.step]!,
      'sport': _$SportEnumMap[instance.sport]!,
      'intent': ?_$TrainingIntentEnumMap[instance.intent],
      'goal_id': ?instance.goalId,
      'goal_name': ?instance.goalName,
      'days': instance.days.map((e) => _$WeekdayEnumMap[e]!).toList(),
      'warm_up_minutes': instance.warmUpMinutes,
    };

const _$WizardStepEnumMap = {
  WizardStep.goal: 'goal',
  WizardStep.aboutYou: 'aboutYou',
  WizardStep.availability: 'availability',
  WizardStep.summary: 'summary',
};

const _$SportEnumMap = {Sport.cycling: 'cycling', Sport.running: 'running'};

const _$TrainingIntentEnumMap = {
  TrainingIntent.race: 'race',
  TrainingIntent.iconicClimb: 'iconicClimb',
  TrainingIntent.improveSkill: 'improveSkill',
  TrainingIntent.keepFit: 'keepFit',
};

const _$WeekdayEnumMap = {
  Weekday.monday: 'monday',
  Weekday.tuesday: 'tuesday',
  Weekday.wednesday: 'wednesday',
  Weekday.thursday: 'thursday',
  Weekday.friday: 'friday',
  Weekday.saturday: 'saturday',
  Weekday.sunday: 'sunday',
};
