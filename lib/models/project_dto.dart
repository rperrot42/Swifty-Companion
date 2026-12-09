import 'package:json_annotation/json_annotation.dart';

part 'project_dto.g.dart';

/// Un projet de 42. `parentId` est renseigné pour un sous-projet.
@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class ProjectDto {
  const ProjectDto({
    required this.id,
    required this.name,
    required this.slug,
    this.parentId,
  });

  final int id;
  final String name;
  final String slug;
  final int? parentId;

  factory ProjectDto.fromJson(Map<String, dynamic> json) =>
      _$ProjectDtoFromJson(json);
}
