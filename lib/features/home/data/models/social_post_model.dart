import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/feed.dart';

part 'social_post_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class SocialPostModel {
  const SocialPostModel({required this.id, required this.author});

  factory SocialPostModel.fromJson(Map<String, dynamic> json) =>
      _$SocialPostModelFromJson(json);

  final String id;
  final String author;

  Map<String, dynamic> toJson() => _$SocialPostModelToJson(this);

  SocialPost toEntity() => SocialPost(id: id, author: author);
}
