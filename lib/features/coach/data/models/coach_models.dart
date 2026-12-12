import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/coach_agent.dart';
import '../../domain/entities/coach_card.dart';
import '../../domain/entities/coach_context.dart';
import '../../domain/entities/coach_conversation.dart';
import '../../domain/entities/coach_message.dart';
import '../../domain/entities/coach_quota.dart';
import '../../domain/entities/coach_reply.dart';
import '../../domain/entities/plan_adjustment.dart';

part 'coach_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class CoachAgentModel {
  const CoachAgentModel({
    required this.id,
    required this.name,
    required this.role,
  });

  factory CoachAgentModel.fromJson(Map<String, dynamic> json) =>
      _$CoachAgentModelFromJson(json);

  final String id;
  final String name;
  final CoachAgentRole role;

  Map<String, dynamic> toJson() => _$CoachAgentModelToJson(this);

  CoachAgent toEntity() => CoachAgent(id: id, name: name, role: role);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class CoachQuotaModel {
  const CoachQuotaModel({
    required this.used,
    required this.limit,
    required this.resetsAt,
  });

  factory CoachQuotaModel.fromJson(Map<String, dynamic> json) =>
      _$CoachQuotaModelFromJson(json);

  final int used;
  final int limit;
  final DateTime resetsAt;

  Map<String, dynamic> toJson() => _$CoachQuotaModelToJson(this);

  CoachQuota toEntity() =>
      CoachQuota(used: used, limit: limit, resetsAt: resetsAt);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PlanAdjustmentProposalModel {
  const PlanAdjustmentProposalModel({
    required this.id,
    required this.kind,
    required this.sessionId,
    required this.plannedTss,
    required this.proposedTss,
    required this.explanation,
    this.proposedMinutes,
    this.newDate,
    this.status = ProposalStatus.pending,
  });

  factory PlanAdjustmentProposalModel.fromJson(Map<String, dynamic> json) =>
      _$PlanAdjustmentProposalModelFromJson(json);

  final String id;
  final PlanAdjustmentKind kind;
  final String sessionId;
  final int plannedTss;
  final int proposedTss;
  final String explanation;
  final int? proposedMinutes;
  final DateTime? newDate;
  final ProposalStatus status;

  Map<String, dynamic> toJson() => _$PlanAdjustmentProposalModelToJson(this);

  PlanAdjustmentProposalModel withStatus(ProposalStatus status) =>
      PlanAdjustmentProposalModel(
        id: id,
        kind: kind,
        sessionId: sessionId,
        plannedTss: plannedTss,
        proposedTss: proposedTss,
        explanation: explanation,
        proposedMinutes: proposedMinutes,
        newDate: newDate,
        status: status,
      );

  PlanAdjustmentProposal toEntity() => PlanAdjustmentProposal(
    id: id,
    kind: kind,
    sessionId: sessionId,
    plannedTss: plannedTss,
    proposedTss: proposedTss,
    explanation: explanation,
    proposedMinutes: proposedMinutes,
    newDate: newDate,
    status: status,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class CoachMetricModel {
  const CoachMetricModel({required this.label, required this.value});

  factory CoachMetricModel.fromJson(Map<String, dynamic> json) =>
      _$CoachMetricModelFromJson(json);

  final String label;
  final String value;

  Map<String, dynamic> toJson() => _$CoachMetricModelToJson(this);
}

/// Tarjeta de una respuesta; [type] dice cuáles campos trae.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CoachCardModel {
  const CoachCardModel({
    required this.type,
    this.proposal,
    this.title,
    this.minutes,
    this.tss,
    this.zone,
    this.metrics = const [],
  });

  factory CoachCardModel.fromJson(Map<String, dynamic> json) =>
      _$CoachCardModelFromJson(json);

  static const proposalType = 'proposal';
  static const sessionSummaryType = 'session_summary';
  static const metricsType = 'metrics';
  static const premiumRequiredType = 'premium_required';

  final String type;
  final PlanAdjustmentProposalModel? proposal;
  final String? title;
  final int? minutes;
  final int? tss;
  final int? zone;
  final List<CoachMetricModel> metrics;

  Map<String, dynamic> toJson() => _$CoachCardModelToJson(this);

  CoachCardModel withProposal(PlanAdjustmentProposalModel p) =>
      CoachCardModel(type: type, proposal: p);

  /// `null` si el tipo es desconocido (versión nueva del backend).
  CoachCard? toEntity() => switch (type) {
    proposalType when proposal != null => CoachProposalCard(
      proposal!.toEntity(),
    ),
    sessionSummaryType => CoachSessionSummaryCard(
      title: title ?? '',
      minutes: minutes ?? 0,
      tss: tss ?? 0,
      zone: zone,
    ),
    metricsType => CoachMetricsCard(
      title: title ?? '',
      metrics: [for (final m in metrics) CoachMetric(m.label, m.value)],
    ),
    premiumRequiredType => const CoachPremiumRequiredCard(),
    _ => null,
  };
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CoachMessageModel {
  const CoachMessageModel({
    required this.id,
    required this.role,
    required this.text,
    required this.sentAt,
    this.status = CoachMessageStatus.done,
    this.suggestions = const [],
    this.card,
  });

  factory CoachMessageModel.fromJson(Map<String, dynamic> json) =>
      _$CoachMessageModelFromJson(json);

  final String id;
  final CoachRole role;
  final String text;
  final DateTime sentAt;
  final CoachMessageStatus status;
  final List<String> suggestions;
  final CoachCardModel? card;

  Map<String, dynamic> toJson() => _$CoachMessageModelToJson(this);

  CoachMessageModel withCard(CoachCardModel card) => CoachMessageModel(
    id: id,
    role: role,
    text: text,
    sentAt: sentAt,
    status: status,
    suggestions: suggestions,
    card: card,
  );

  CoachMessage toEntity() => CoachMessage(
    id: id,
    role: role,
    text: text,
    sentAt: sentAt,
    status: status,
    suggestions: suggestions,
    card: card?.toEntity(),
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CoachConversationModel {
  const CoachConversationModel({
    required this.agent,
    required this.messages,
    required this.quota,
    this.style,
  });

  factory CoachConversationModel.fromJson(Map<String, dynamic> json) =>
      _$CoachConversationModelFromJson(json);

  final CoachAgentModel agent;
  final CoachStyle? style;
  final List<CoachMessageModel> messages;
  final CoachQuotaModel quota;

  Map<String, dynamic> toJson() => _$CoachConversationModelToJson(this);

  CoachConversation toEntity() => CoachConversation(
    agent: agent.toEntity(),
    style: style,
    messages: [for (final m in messages) m.toEntity()],
    quota: quota.toEntity(),
  );
}

/// Un trozo del flujo de respuesta (ver `CoachRemoteDataSource`).
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CoachReplyChunkModel {
  const CoachReplyChunkModel({
    required this.type,
    this.messageId,
    this.sentAt,
    this.text,
    this.items = const [],
    this.card,
    this.quota,
  });

  factory CoachReplyChunkModel.fromJson(Map<String, dynamic> json) =>
      _$CoachReplyChunkModelFromJson(json);

  const CoachReplyChunkModel.started(String id, DateTime at)
    : this(type: startedType, messageId: id, sentAt: at);
  const CoachReplyChunkModel.delta(String text)
    : this(type: deltaType, text: text);
  const CoachReplyChunkModel.suggestions(List<String> items)
    : this(type: suggestionsType, items: items);
  const CoachReplyChunkModel.card(CoachCardModel card)
    : this(type: cardType, card: card);
  const CoachReplyChunkModel.done(CoachQuotaModel quota)
    : this(type: doneType, quota: quota);

  static const startedType = 'started';
  static const deltaType = 'delta';
  static const suggestionsType = 'suggestions';
  static const cardType = 'card';
  static const doneType = 'done';

  final String type;
  final String? messageId;
  final DateTime? sentAt;
  final String? text;
  final List<String> items;
  final CoachCardModel? card;
  final CoachQuotaModel? quota;

  Map<String, dynamic> toJson() => _$CoachReplyChunkModelToJson(this);

  /// `null` si el trozo no se entiende (se ignora).
  CoachReplyEvent? toEvent() => switch (type) {
    startedType when messageId != null && sentAt != null => CoachReplyStarted(
      messageId!,
      sentAt!,
    ),
    deltaType when text != null => CoachReplyDelta(text!),
    suggestionsType => CoachReplySuggestions(items),
    cardType => switch (card?.toEntity()) {
      final CoachCard c => CoachReplyCard(c),
      null => null,
    },
    doneType when quota != null => CoachReplyDone(quota!.toEntity()),
    _ => null,
  };
}

@JsonSerializable(fieldRename: FieldRename.snake)
class CoachSessionContextModel {
  const CoachSessionContextModel({
    required this.id,
    required this.date,
    required this.minutes,
    required this.tss,
    this.name,
  });

  factory CoachSessionContextModel.fromJson(Map<String, dynamic> json) =>
      _$CoachSessionContextModelFromJson(json);

  factory CoachSessionContextModel.fromEntity(CoachSessionSnapshot s) =>
      CoachSessionContextModel(
        id: s.id,
        date: s.date,
        minutes: s.minutes,
        tss: s.tss,
        name: s.name,
      );

  final String id;
  final DateTime date;
  final int minutes;
  final int tss;
  final String? name;

  Map<String, dynamic> toJson() => _$CoachSessionContextModelToJson(this);
}

/// Lo que se manda con cada mensaje.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CoachSendRequestModel {
  const CoachSendRequestModel({
    required this.agentId,
    required this.messageId,
    required this.text,
    this.origin = CoachOrigin.tab,
    this.premium = false,
    this.firstName,
    this.session,
  });

  factory CoachSendRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CoachSendRequestModelFromJson(json);

  final String agentId;
  final String messageId;
  final String text;
  final CoachOrigin origin;
  final bool premium;
  final String? firstName;
  final CoachSessionContextModel? session;

  Map<String, dynamic> toJson() => _$CoachSendRequestModelToJson(this);
}
