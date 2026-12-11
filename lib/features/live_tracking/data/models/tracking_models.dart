import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/live_tracking.dart';

part 'tracking_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class TrackingContactModel {
  const TrackingContactModel({
    required this.id,
    required this.name,
    required this.phone,
  });

  factory TrackingContactModel.fromJson(Map<String, dynamic> json) =>
      _$TrackingContactModelFromJson(json);

  final String id;
  final String name;
  final String phone;

  Map<String, dynamic> toJson() => _$TrackingContactModelToJson(this);

  TrackingContact toEntity() =>
      TrackingContact(id: id, name: name, phone: phone);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TrackingRecipientModel {
  const TrackingRecipientModel({
    required this.phone,
    this.name,
    this.failed = false,
  });

  factory TrackingRecipientModel.fromJson(Map<String, dynamic> json) =>
      _$TrackingRecipientModelFromJson(json);

  final String? name;
  final String phone;
  final bool failed;

  Map<String, dynamic> toJson() => _$TrackingRecipientModelToJson(this);

  TrackingRecipient toEntity() =>
      TrackingRecipient(name: name, phone: phone, failed: failed);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class LiveTrackingModel {
  const LiveTrackingModel({
    required this.id,
    required this.recipients,
    required this.startedAt,
    this.heightM,
  });

  factory LiveTrackingModel.fromJson(Map<String, dynamic> json) =>
      _$LiveTrackingModelFromJson(json);

  final String id;
  final List<TrackingRecipientModel> recipients;
  final DateTime startedAt;
  final double? heightM;

  Map<String, dynamic> toJson() => _$LiveTrackingModelToJson(this);

  LiveTracking toEntity() => LiveTracking(
    id: id,
    recipients: [for (final r in recipients) r.toEntity()],
    startedAt: startedAt,
    heightM: heightM,
  );
}
