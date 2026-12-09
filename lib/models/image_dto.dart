import 'package:json_annotation/json_annotation.dart';

part 'image_dto.g.dart';

/// La photo de profil : `link` (originale) et plusieurs tailles dans `versions`.
/// Tout peut être `null` pour un compte sans photo.
@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class ImageDto {
  const ImageDto({this.link, this.versions});

  final String? link;
  final ImageVersionsDto? versions;

  factory ImageDto.fromJson(Map<String, dynamic> json) =>
      _$ImageDtoFromJson(json);
}

@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class ImageVersionsDto {
  const ImageVersionsDto({this.large, this.medium, this.small, this.micro});

  final String? large;
  final String? medium;
  final String? small;
  final String? micro;

  factory ImageVersionsDto.fromJson(Map<String, dynamic> json) =>
      _$ImageVersionsDtoFromJson(json);
}
