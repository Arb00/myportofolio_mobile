import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Satu pengalaman, sesuai `ExperienceSerializer` di `/api/v1/experience/`.
/// Field dengan `includeToJson: false` diisi server dan hanya bisa dibaca.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  // UUID dari Django, jadi bertipe String.
  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String category;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;
  final String description;
  // Server mengirim null jika thumbnail tidak diisi.
  @JsonKey(defaultValue: '')
  final String thumbnail;
  @JsonKey(includeToJson: false)
  final DateTime? startedAt;
  final DateTime? endedAt;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  const Experience({
    this.id,
    required this.title,
    required this.category,
    this.categoryDisplay = '',
    required this.description,
    this.thumbnail = '',
    this.startedAt,
    this.endedAt,
    this.isOngoing = false,
    this.starCount = 0,
    this.isStarred = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
