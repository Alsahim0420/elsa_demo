// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coach_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoachAgentModel _$CoachAgentModelFromJson(Map<String, dynamic> json) =>
    CoachAgentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      role: $enumDecode(_$CoachAgentRoleEnumMap, json['role']),
    );

Map<String, dynamic> _$CoachAgentModelToJson(CoachAgentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'role': _$CoachAgentRoleEnumMap[instance.role]!,
    };

const _$CoachAgentRoleEnumMap = {
  CoachAgentRole.coach: 'coach',
  CoachAgentRole.nutritionist: 'nutritionist',
  CoachAgentRole.wellbeing: 'wellbeing',
};

CoachQuotaModel _$CoachQuotaModelFromJson(Map<String, dynamic> json) =>
    CoachQuotaModel(
      used: (json['used'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      resetsAt: DateTime.parse(json['resets_at'] as String),
    );

Map<String, dynamic> _$CoachQuotaModelToJson(CoachQuotaModel instance) =>
    <String, dynamic>{
      'used': instance.used,
      'limit': instance.limit,
      'resets_at': instance.resetsAt.toIso8601String(),
    };

PlanAdjustmentProposalModel _$PlanAdjustmentProposalModelFromJson(
  Map<String, dynamic> json,
) => PlanAdjustmentProposalModel(
  id: json['id'] as String,
  kind: $enumDecode(_$PlanAdjustmentKindEnumMap, json['kind']),
  sessionId: json['session_id'] as String,
  plannedTss: (json['planned_tss'] as num).toInt(),
  proposedTss: (json['proposed_tss'] as num).toInt(),
  explanation: json['explanation'] as String,
  proposedMinutes: (json['proposed_minutes'] as num?)?.toInt(),
  newDate: json['new_date'] == null
      ? null
      : DateTime.parse(json['new_date'] as String),
  status:
      $enumDecodeNullable(_$ProposalStatusEnumMap, json['status']) ??
      ProposalStatus.pending,
);

Map<String, dynamic> _$PlanAdjustmentProposalModelToJson(
  PlanAdjustmentProposalModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': _$PlanAdjustmentKindEnumMap[instance.kind]!,
  'session_id': instance.sessionId,
  'planned_tss': instance.plannedTss,
  'proposed_tss': instance.proposedTss,
  'explanation': instance.explanation,
  'proposed_minutes': instance.proposedMinutes,
  'new_date': instance.newDate?.toIso8601String(),
  'status': _$ProposalStatusEnumMap[instance.status]!,
};

const _$PlanAdjustmentKindEnumMap = {
  PlanAdjustmentKind.soften: 'soften',
  PlanAdjustmentKind.move: 'move',
  PlanAdjustmentKind.rest: 'rest',
};

const _$ProposalStatusEnumMap = {
  ProposalStatus.pending: 'pending',
  ProposalStatus.applying: 'applying',
  ProposalStatus.applied: 'applied',
  ProposalStatus.rejected: 'rejected',
  ProposalStatus.failed: 'failed',
};

CoachMetricModel _$CoachMetricModelFromJson(Map<String, dynamic> json) =>
    CoachMetricModel(
      label: json['label'] as String,
      value: json['value'] as String,
    );

Map<String, dynamic> _$CoachMetricModelToJson(CoachMetricModel instance) =>
    <String, dynamic>{'label': instance.label, 'value': instance.value};

CoachCardModel _$CoachCardModelFromJson(Map<String, dynamic> json) =>
    CoachCardModel(
      type: json['type'] as String,
      proposal: json['proposal'] == null
          ? null
          : PlanAdjustmentProposalModel.fromJson(
              json['proposal'] as Map<String, dynamic>,
            ),
      title: json['title'] as String?,
      minutes: (json['minutes'] as num?)?.toInt(),
      tss: (json['tss'] as num?)?.toInt(),
      zone: (json['zone'] as num?)?.toInt(),
      metrics:
          (json['metrics'] as List<dynamic>?)
              ?.map((e) => CoachMetricModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$CoachCardModelToJson(CoachCardModel instance) =>
    <String, dynamic>{
      'type': instance.type,
      'proposal': instance.proposal?.toJson(),
      'title': instance.title,
      'minutes': instance.minutes,
      'tss': instance.tss,
      'zone': instance.zone,
      'metrics': instance.metrics.map((e) => e.toJson()).toList(),
    };

CoachMessageModel _$CoachMessageModelFromJson(Map<String, dynamic> json) =>
    CoachMessageModel(
      id: json['id'] as String,
      role: $enumDecode(_$CoachRoleEnumMap, json['role']),
      text: json['text'] as String,
      sentAt: DateTime.parse(json['sent_at'] as String),
      status:
          $enumDecodeNullable(_$CoachMessageStatusEnumMap, json['status']) ??
          CoachMessageStatus.done,
      suggestions:
          (json['suggestions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      card: json['card'] == null
          ? null
          : CoachCardModel.fromJson(json['card'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CoachMessageModelToJson(CoachMessageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'role': _$CoachRoleEnumMap[instance.role]!,
      'text': instance.text,
      'sent_at': instance.sentAt.toIso8601String(),
      'status': _$CoachMessageStatusEnumMap[instance.status]!,
      'suggestions': instance.suggestions,
      'card': instance.card?.toJson(),
    };

const _$CoachRoleEnumMap = {CoachRole.user: 'user', CoachRole.coach: 'coach'};

const _$CoachMessageStatusEnumMap = {
  CoachMessageStatus.sending: 'sending',
  CoachMessageStatus.streaming: 'streaming',
  CoachMessageStatus.done: 'done',
  CoachMessageStatus.failed: 'failed',
  CoachMessageStatus.rejected: 'rejected',
  CoachMessageStatus.cancelled: 'cancelled',
};

CoachConversationModel _$CoachConversationModelFromJson(
  Map<String, dynamic> json,
) => CoachConversationModel(
  agent: CoachAgentModel.fromJson(json['agent'] as Map<String, dynamic>),
  messages: (json['messages'] as List<dynamic>)
      .map((e) => CoachMessageModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  quota: CoachQuotaModel.fromJson(json['quota'] as Map<String, dynamic>),
  style: $enumDecodeNullable(_$CoachStyleEnumMap, json['style']),
);

Map<String, dynamic> _$CoachConversationModelToJson(
  CoachConversationModel instance,
) => <String, dynamic>{
  'agent': instance.agent.toJson(),
  'style': _$CoachStyleEnumMap[instance.style],
  'messages': instance.messages.map((e) => e.toJson()).toList(),
  'quota': instance.quota.toJson(),
};

const _$CoachStyleEnumMap = {
  CoachStyle.motivator: 'motivator',
  CoachStyle.technical: 'technical',
  CoachStyle.friendly: 'friendly',
  CoachStyle.strict: 'strict',
};

CoachReplyChunkModel _$CoachReplyChunkModelFromJson(
  Map<String, dynamic> json,
) => CoachReplyChunkModel(
  type: json['type'] as String,
  messageId: json['message_id'] as String?,
  sentAt: json['sent_at'] == null
      ? null
      : DateTime.parse(json['sent_at'] as String),
  text: json['text'] as String?,
  items:
      (json['items'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  card: json['card'] == null
      ? null
      : CoachCardModel.fromJson(json['card'] as Map<String, dynamic>),
  quota: json['quota'] == null
      ? null
      : CoachQuotaModel.fromJson(json['quota'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CoachReplyChunkModelToJson(
  CoachReplyChunkModel instance,
) => <String, dynamic>{
  'type': instance.type,
  'message_id': instance.messageId,
  'sent_at': instance.sentAt?.toIso8601String(),
  'text': instance.text,
  'items': instance.items,
  'card': instance.card?.toJson(),
  'quota': instance.quota?.toJson(),
};

CoachSessionContextModel _$CoachSessionContextModelFromJson(
  Map<String, dynamic> json,
) => CoachSessionContextModel(
  id: json['id'] as String,
  date: DateTime.parse(json['date'] as String),
  minutes: (json['minutes'] as num).toInt(),
  tss: (json['tss'] as num).toInt(),
  name: json['name'] as String?,
);

Map<String, dynamic> _$CoachSessionContextModelToJson(
  CoachSessionContextModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'date': instance.date.toIso8601String(),
  'minutes': instance.minutes,
  'tss': instance.tss,
  'name': instance.name,
};

CoachSendRequestModel _$CoachSendRequestModelFromJson(
  Map<String, dynamic> json,
) => CoachSendRequestModel(
  agentId: json['agent_id'] as String,
  messageId: json['message_id'] as String,
  text: json['text'] as String,
  origin:
      $enumDecodeNullable(_$CoachOriginEnumMap, json['origin']) ??
      CoachOrigin.tab,
  premium: json['premium'] as bool? ?? false,
  firstName: json['first_name'] as String?,
  session: json['session'] == null
      ? null
      : CoachSessionContextModel.fromJson(
          json['session'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$CoachSendRequestModelToJson(
  CoachSendRequestModel instance,
) => <String, dynamic>{
  'agent_id': instance.agentId,
  'message_id': instance.messageId,
  'text': instance.text,
  'origin': _$CoachOriginEnumMap[instance.origin]!,
  'premium': instance.premium,
  'first_name': instance.firstName,
  'session': instance.session?.toJson(),
};

const _$CoachOriginEnumMap = {
  CoachOrigin.tab: 'tab',
  CoachOrigin.home: 'home',
  CoachOrigin.training: 'training',
  CoachOrigin.session: 'session',
};
