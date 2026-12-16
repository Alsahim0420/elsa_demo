import 'package:json_annotation/json_annotation.dart';

import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/push_permission.dart';

part 'notification_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class NotificationActorModel {
  const NotificationActorModel({
    required this.id,
    required this.name,
    this.photoUrl,
  });

  factory NotificationActorModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationActorModelFromJson(json);

  factory NotificationActorModel.fromEntity(PersonRef p) =>
      NotificationActorModel(id: p.id, name: p.name, photoUrl: p.photoUrl);

  final String id;
  final String name;
  final String? photoUrl;

  Map<String, dynamic> toJson() => _$NotificationActorModelToJson(this);

  PersonRef toEntity() => PersonRef(id: id, name: name, photoUrl: photoUrl);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class NotificationTargetModel {
  const NotificationTargetModel({
    required this.kind,
    required this.id,
    this.name = '',
    this.available = true,
  });

  factory NotificationTargetModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationTargetModelFromJson(json);

  factory NotificationTargetModel.fromEntity(NotificationTarget t) =>
      NotificationTargetModel(
        kind: t.kind,
        id: t.id,
        name: t.name,
        available: t.available,
      );

  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final NotificationTargetKind? kind;
  final String id;
  final String name;
  final bool available;

  Map<String, dynamic> toJson() => _$NotificationTargetModelToJson(this);

  /// Un destino que la app no conoce se trata como no disponible.
  NotificationTarget toEntity() => NotificationTarget(
    kind: kind ?? NotificationTargetKind.club,
    id: id,
    name: name,
    available: available && kind != null,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class NotificationActionModel {
  const NotificationActionModel({
    required this.kind,
    this.state = NotificationActionState.pending,
    this.requestId,
  });

  factory NotificationActionModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationActionModelFromJson(json);

  factory NotificationActionModel.fromEntity(NotificationAction a) =>
      NotificationActionModel(
        kind: a.kind,
        state: a.state,
        requestId: a.requestId,
      );

  final NotificationActionKind kind;
  final NotificationActionState state;
  final String? requestId;

  Map<String, dynamic> toJson() => _$NotificationActionModelToJson(this);

  NotificationAction toEntity() =>
      NotificationAction(kind: kind, state: state, requestId: requestId);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.target,
    this.read = false,
    this.actor,
    this.othersCount = 0,
    this.clubName,
    this.eventAt,
    this.admin = false,
    this.preview,
    this.action,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  factory NotificationModel.fromEntity(AppNotification n) => NotificationModel(
    id: n.id,
    type: n.type,
    createdAt: n.createdAt,
    target: NotificationTargetModel.fromEntity(n.target),
    read: n.read,
    actor: n.actor == null ? null : NotificationActorModel.fromEntity(n.actor!),
    othersCount: n.othersCount,
    clubName: n.clubName,
    eventAt: n.eventAt,
    admin: n.admin,
    preview: n.preview,
    action: n.action == null
        ? null
        : NotificationActionModel.fromEntity(n.action!),
  );

  final String id;

  /// `null` si el servidor manda un tipo nuevo que esta versión no conoce:
  /// se descarta.
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final NotificationType? type;
  final DateTime createdAt;
  final NotificationTargetModel target;
  final bool read;
  final NotificationActorModel? actor;
  final int othersCount;
  final String? clubName;
  final DateTime? eventAt;
  final bool admin;
  final String? preview;
  final NotificationActionModel? action;

  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);

  NotificationModel copyWith({
    bool? read,
    NotificationActionModel? action,
    DateTime? createdAt,
  }) => NotificationModel(
    id: id,
    type: type,
    createdAt: createdAt ?? this.createdAt,
    target: target,
    read: read ?? this.read,
    actor: actor,
    othersCount: othersCount,
    clubName: clubName,
    eventAt: eventAt,
    admin: admin,
    preview: preview,
    action: action ?? this.action,
  );

  /// `null` con un tipo desconocido.
  AppNotification? toEntity() {
    final t = type;
    if (t == null) return null;
    return AppNotification(
      id: id,
      type: t,
      createdAt: createdAt,
      target: target.toEntity(),
      read: read,
      actor: actor?.toEntity(),
      othersCount: othersCount,
      clubName: clubName,
      eventAt: eventAt,
      admin: admin,
      preview: preview,
      action: action?.toEntity(),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class NotificationPageModel {
  const NotificationPageModel({
    this.items = const [],
    this.nextCursor,
    this.unreadCount = 0,
  });

  factory NotificationPageModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationPageModelFromJson(json);

  final List<NotificationModel> items;
  final String? nextCursor;
  final int unreadCount;

  Map<String, dynamic> toJson() => _$NotificationPageModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ReminderModel {
  const ReminderModel({required this.at, required this.notification});

  factory ReminderModel.fromJson(Map<String, dynamic> json) =>
      _$ReminderModelFromJson(json);

  factory ReminderModel.fromEntity(Reminder r) => ReminderModel(
    at: r.at,
    notification: NotificationModel.fromEntity(r.notification),
  );

  final DateTime at;
  final NotificationModel notification;

  Map<String, dynamic> toJson() => _$ReminderModelToJson(this);

  Reminder? toEntity() {
    final n = notification.toEntity();
    return n == null ? null : Reminder(at: at, notification: n);
  }
}

/// Lo que se envía al registrar el teléfono.
@JsonSerializable(fieldRename: FieldRename.snake)
class DeviceRegistrationModel {
  const DeviceRegistrationModel({
    required this.token,
    required this.platform,
    required this.timeZone,
    this.locale = 'es-CO',
  });

  factory DeviceRegistrationModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceRegistrationModelFromJson(json);

  final String token;

  /// `ios` o `android`.
  final String platform;
  final String timeZone;
  final String locale;

  Map<String, dynamic> toJson() => _$DeviceRegistrationModelToJson(this);
}
