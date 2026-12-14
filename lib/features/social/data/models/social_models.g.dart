// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostAuthorModel _$PostAuthorModelFromJson(Map<String, dynamic> json) =>
    PostAuthorModel(
      id: json['id'] as String,
      name: json['name'] as String,
      photoUrl: json['photo_url'] as String?,
    );

Map<String, dynamic> _$PostAuthorModelToJson(PostAuthorModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'photo_url': instance.photoUrl,
    };

ActivityFiguresModel _$ActivityFiguresModelFromJson(
  Map<String, dynamic> json,
) => ActivityFiguresModel(
  distanceKm: (json['distance_km'] as num?)?.toDouble(),
  minutes: (json['minutes'] as num?)?.toInt(),
  trimps: (json['trimps'] as num?)?.toInt(),
  tss: (json['tss'] as num?)?.toInt(),
  elevationM: (json['elevation_m'] as num?)?.toInt(),
  paceSecondsPerKm: (json['pace_seconds_per_km'] as num?)?.toInt(),
);

Map<String, dynamic> _$ActivityFiguresModelToJson(
  ActivityFiguresModel instance,
) => <String, dynamic>{
  'distance_km': instance.distanceKm,
  'minutes': instance.minutes,
  'trimps': instance.trimps,
  'tss': instance.tss,
  'elevation_m': instance.elevationM,
  'pace_seconds_per_km': instance.paceSecondsPerKm,
};

SocialPostModel _$SocialPostModelFromJson(
  Map<String, dynamic> json,
) => SocialPostModel(
  id: json['id'] as String,
  author: PostAuthorModel.fromJson(json['author'] as Map<String, dynamic>),
  kind: $enumDecode(_$PostKindEnumMap, json['kind']),
  createdAt: DateTime.parse(json['created_at'] as String),
  title: json['title'] as String? ?? '',
  text: json['text'] as String? ?? '',
  sport: $enumDecodeNullable(_$PostSportEnumMap, json['sport']),
  visual:
      $enumDecodeNullable(_$PostVisualEnumMap, json['visual']) ??
      PostVisual.none,
  figures: json['figures'] == null
      ? const ActivityFiguresModel()
      : ActivityFiguresModel.fromJson(json['figures'] as Map<String, dynamic>),
  photos:
      (json['photos'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  clubs:
      (json['clubs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  visibility:
      $enumDecodeNullable(_$ActivityVisibilityEnumMap, json['visibility']) ??
      ActivityVisibility.everyone,
  likes: (json['likes'] as num?)?.toInt() ?? 0,
  comments: (json['comments'] as num?)?.toInt() ?? 0,
  likedByMe: json['liked_by_me'] as bool? ?? false,
);

Map<String, dynamic> _$SocialPostModelToJson(SocialPostModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author.toJson(),
      'kind': _$PostKindEnumMap[instance.kind]!,
      'created_at': instance.createdAt.toIso8601String(),
      'title': instance.title,
      'text': instance.text,
      'sport': _$PostSportEnumMap[instance.sport],
      'visual': _$PostVisualEnumMap[instance.visual]!,
      'figures': instance.figures.toJson(),
      'photos': instance.photos,
      'clubs': instance.clubs,
      'visibility': _$ActivityVisibilityEnumMap[instance.visibility]!,
      'likes': instance.likes,
      'comments': instance.comments,
      'liked_by_me': instance.likedByMe,
    };

const _$PostKindEnumMap = {
  PostKind.activity: 'activity',
  PostKind.text: 'text',
  PostKind.achievement: 'achievement',
};

const _$PostSportEnumMap = {
  PostSport.cycling: 'cycling',
  PostSport.running: 'running',
};

const _$PostVisualEnumMap = {
  PostVisual.none: 'none',
  PostVisual.route: 'route',
  PostVisual.heartRate: 'heartRate',
};

const _$ActivityVisibilityEnumMap = {
  ActivityVisibility.everyone: 'everyone',
  ActivityVisibility.followers: 'followers',
  ActivityVisibility.onlyMe: 'onlyMe',
};

PostPageModel _$PostPageModelFromJson(Map<String, dynamic> json) =>
    PostPageModel(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => SocialPostModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      nextCursor: json['next_cursor'] as String?,
      followsAnyone: json['follows_anyone'] as bool? ?? true,
    );

Map<String, dynamic> _$PostPageModelToJson(PostPageModel instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'next_cursor': instance.nextCursor,
      'follows_anyone': instance.followsAnyone,
    };

CreatePostRequestModel _$CreatePostRequestModelFromJson(
  Map<String, dynamic> json,
) => CreatePostRequestModel(
  title: json['title'] as String,
  text: json['text'] as String,
  visibility: $enumDecode(_$ActivityVisibilityEnumMap, json['visibility']),
  sessionId: json['session_id'] as String?,
  achievementId: json['achievement_id'] as String?,
  sport: $enumDecodeNullable(_$PostSportEnumMap, json['sport']),
  figures: json['figures'] == null
      ? const ActivityFiguresModel()
      : ActivityFiguresModel.fromJson(json['figures'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CreatePostRequestModelToJson(
  CreatePostRequestModel instance,
) => <String, dynamic>{
  'title': instance.title,
  'text': instance.text,
  'visibility': _$ActivityVisibilityEnumMap[instance.visibility]!,
  'session_id': instance.sessionId,
  'achievement_id': instance.achievementId,
  'sport': _$PostSportEnumMap[instance.sport],
  'figures': instance.figures.toJson(),
};

PostCommentModel _$PostCommentModelFromJson(Map<String, dynamic> json) =>
    PostCommentModel(
      id: json['id'] as String,
      author: PostAuthorModel.fromJson(json['author'] as Map<String, dynamic>),
      text: json['text'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$PostCommentModelToJson(PostCommentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author.toJson(),
      'text': instance.text,
      'created_at': instance.createdAt.toIso8601String(),
    };

CommentPageModel _$CommentPageModelFromJson(Map<String, dynamic> json) =>
    CommentPageModel(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => PostCommentModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$CommentPageModelToJson(CommentPageModel instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'next_cursor': instance.nextCursor,
    };

AthleteModel _$AthleteModelFromJson(Map<String, dynamic> json) => AthleteModel(
  id: json['id'] as String,
  name: json['name'] as String,
  photoUrl: json['photo_url'] as String?,
  level: $enumDecodeNullable(_$SportLevelEnumMap, json['level']),
  country: json['country'] as String? ?? '',
  following: (json['following'] as num?)?.toInt() ?? 0,
  followers: (json['followers'] as num?)?.toInt() ?? 0,
  isFollowing: json['is_following'] as bool? ?? false,
  visibility:
      $enumDecodeNullable(_$ProfileVisibilityEnumMap, json['visibility']) ??
      ProfileVisibility.public,
);

Map<String, dynamic> _$AthleteModelToJson(AthleteModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'photo_url': instance.photoUrl,
      'level': _$SportLevelEnumMap[instance.level],
      'country': instance.country,
      'following': instance.following,
      'followers': instance.followers,
      'is_following': instance.isFollowing,
      'visibility': _$ProfileVisibilityEnumMap[instance.visibility]!,
    };

const _$SportLevelEnumMap = {
  SportLevel.beginner: 'beginner',
  SportLevel.intermediate: 'intermediate',
  SportLevel.advanced: 'advanced',
};

const _$ProfileVisibilityEnumMap = {
  ProfileVisibility.public: 'public',
  ProfileVisibility.followers: 'followers',
};

SocialCountsModel _$SocialCountsModelFromJson(Map<String, dynamic> json) =>
    SocialCountsModel(
      following: (json['following'] as num?)?.toInt() ?? 0,
      followers: (json['followers'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$SocialCountsModelToJson(SocialCountsModel instance) =>
    <String, dynamic>{
      'following': instance.following,
      'followers': instance.followers,
    };
