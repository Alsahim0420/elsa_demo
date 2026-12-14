import '../../../../core/domain/person_ref.dart';
import '../../../../core/domain/cursor_page.dart';

import 'package:json_annotation/json_annotation.dart';

import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/athlete.dart';
import '../../domain/entities/post_comment.dart';
import '../../domain/entities/social_post.dart';

part 'social_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class PostAuthorModel {
  const PostAuthorModel({required this.id, required this.name, this.photoUrl});

  factory PostAuthorModel.fromJson(Map<String, dynamic> json) =>
      _$PostAuthorModelFromJson(json);

  factory PostAuthorModel.fromEntity(PersonRef a) =>
      PostAuthorModel(id: a.id, name: a.name, photoUrl: a.photoUrl);

  final String id;
  final String name;
  final String? photoUrl;

  Map<String, dynamic> toJson() => _$PostAuthorModelToJson(this);

  PersonRef toEntity() => PersonRef(id: id, name: name, photoUrl: photoUrl);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ActivityFiguresModel {
  const ActivityFiguresModel({
    this.distanceKm,
    this.minutes,
    this.trimps,
    this.tss,
    this.elevationM,
    this.paceSecondsPerKm,
  });

  factory ActivityFiguresModel.fromJson(Map<String, dynamic> json) =>
      _$ActivityFiguresModelFromJson(json);

  factory ActivityFiguresModel.fromEntity(ActivityFigures f) =>
      ActivityFiguresModel(
        distanceKm: f.distanceKm,
        minutes: f.minutes,
        trimps: f.trimps,
        tss: f.tss,
        elevationM: f.elevationM,
        paceSecondsPerKm: f.paceSecondsPerKm,
      );

  final double? distanceKm;
  final int? minutes;
  final int? trimps;
  final int? tss;
  final int? elevationM;
  final int? paceSecondsPerKm;

  Map<String, dynamic> toJson() => _$ActivityFiguresModelToJson(this);

  ActivityFigures toEntity() => ActivityFigures(
    distanceKm: distanceKm,
    minutes: minutes,
    trimps: trimps,
    tss: tss,
    elevationM: elevationM,
    paceSecondsPerKm: paceSecondsPerKm,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class SocialPostModel {
  const SocialPostModel({
    required this.id,
    required this.author,
    required this.kind,
    required this.createdAt,
    this.title = '',
    this.text = '',
    this.sport,
    this.visual = PostVisual.none,
    this.figures = const ActivityFiguresModel(),
    this.photos = const [],
    this.clubs = const [],
    this.visibility = ActivityVisibility.everyone,
    this.likes = 0,
    this.comments = 0,
    this.likedByMe = false,
  });

  factory SocialPostModel.fromJson(Map<String, dynamic> json) =>
      _$SocialPostModelFromJson(json);

  final String id;
  final PostAuthorModel author;
  final PostKind kind;
  final DateTime createdAt;
  final String title;
  final String text;
  final PostSport? sport;
  final PostVisual visual;
  final ActivityFiguresModel figures;
  final List<String> photos;
  final List<String> clubs;
  final ActivityVisibility visibility;
  final int likes;
  final int comments;
  final bool likedByMe;

  Map<String, dynamic> toJson() => _$SocialPostModelToJson(this);

  SocialPost toEntity() => SocialPost(
    id: id,
    author: author.toEntity(),
    kind: kind,
    createdAt: createdAt,
    title: title,
    text: text,
    sport: sport,
    visual: visual,
    figures: figures.toEntity(),
    photos: photos,
    clubs: clubs,
    visibility: visibility,
    likes: likes,
    comments: comments,
    likedByMe: likedByMe,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PostPageModel {
  const PostPageModel({
    this.items = const [],
    this.nextCursor,
    this.followsAnyone = true,
  });

  factory PostPageModel.fromJson(Map<String, dynamic> json) =>
      _$PostPageModelFromJson(json);

  final List<SocialPostModel> items;
  final String? nextCursor;
  final bool followsAnyone;

  Map<String, dynamic> toJson() => _$PostPageModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CreatePostRequestModel {
  const CreatePostRequestModel({
    required this.title,
    required this.text,
    required this.visibility,
    this.sessionId,
    this.achievementId,
    this.sport,
    this.figures = const ActivityFiguresModel(),
  });

  factory CreatePostRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreatePostRequestModelFromJson(json);

  factory CreatePostRequestModel.fromEntity(PostDraft d) =>
      CreatePostRequestModel(
        title: d.title,
        text: d.text,
        visibility: d.visibility,
        sessionId: d.sessionId,
        achievementId: d.achievementId,
        sport: d.sport,
        figures: ActivityFiguresModel.fromEntity(d.figures),
      );

  final String title;
  final String text;
  final ActivityVisibility visibility;
  final String? sessionId;
  final String? achievementId;
  final PostSport? sport;
  final ActivityFiguresModel figures;

  Map<String, dynamic> toJson() => _$CreatePostRequestModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PostCommentModel {
  const PostCommentModel({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  factory PostCommentModel.fromJson(Map<String, dynamic> json) =>
      _$PostCommentModelFromJson(json);

  final String id;
  final PostAuthorModel author;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => _$PostCommentModelToJson(this);

  PostComment toEntity() => PostComment(
    id: id,
    author: author.toEntity(),
    text: text,
    createdAt: createdAt,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CommentPageModel {
  const CommentPageModel({this.items = const [], this.nextCursor});

  factory CommentPageModel.fromJson(Map<String, dynamic> json) =>
      _$CommentPageModelFromJson(json);

  final List<PostCommentModel> items;
  final String? nextCursor;

  Map<String, dynamic> toJson() => _$CommentPageModelToJson(this);

  CursorPage<PostComment> toEntity() => CursorPage(
    items: [for (final c in items) c.toEntity()],
    nextCursor: nextCursor,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class AthleteModel {
  const AthleteModel({
    required this.id,
    required this.name,
    this.photoUrl,
    this.level,
    this.country = '',
    this.following = 0,
    this.followers = 0,
    this.isFollowing = false,
    this.visibility = ProfileVisibility.public,
  });

  factory AthleteModel.fromJson(Map<String, dynamic> json) =>
      _$AthleteModelFromJson(json);

  final String id;
  final String name;
  final String? photoUrl;
  final SportLevel? level;
  final String country;
  final int following;
  final int followers;
  final bool isFollowing;
  final ProfileVisibility visibility;

  Map<String, dynamic> toJson() => _$AthleteModelToJson(this);

  Athlete toEntity() => Athlete(
    id: id,
    name: name,
    photoUrl: photoUrl,
    level: level,
    country: country,
    following: following,
    followers: followers,
    isFollowing: isFollowing,
    visibility: visibility,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class SocialCountsModel {
  const SocialCountsModel({this.following = 0, this.followers = 0});

  factory SocialCountsModel.fromJson(Map<String, dynamic> json) =>
      _$SocialCountsModelFromJson(json);

  final int following;
  final int followers;

  Map<String, dynamic> toJson() => _$SocialCountsModelToJson(this);

  SocialCounts toEntity() =>
      SocialCounts(following: following, followers: followers);
}
