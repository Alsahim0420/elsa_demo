// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_goal_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrainingGoalModel _$TrainingGoalModelFromJson(Map<String, dynamic> json) =>
    TrainingGoalModel(
      id: json['id'] as String,
      name: json['name'] as String,
      sport: $enumDecode(_$SportEnumMap, json['sport']),
      intent: $enumDecode(_$TrainingIntentEnumMap, json['intent']),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$TrainingGoalModelToJson(TrainingGoalModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sport': _$SportEnumMap[instance.sport]!,
      'intent': _$TrainingIntentEnumMap[instance.intent]!,
      'description': instance.description,
    };

const _$SportEnumMap = {Sport.cycling: 'cycling', Sport.running: 'running'};

const _$TrainingIntentEnumMap = {
  TrainingIntent.race: 'race',
  TrainingIntent.iconicClimb: 'iconicClimb',
  TrainingIntent.improveSkill: 'improveSkill',
  TrainingIntent.keepFit: 'keepFit',
};
