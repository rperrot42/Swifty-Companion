import 'package:json_annotation/json_annotation.dart';

import 'project_dto.dart';

part 'project_user_dto.g.dart';

/// La participation d'un étudiant à un projet.
///
/// - `status` : `finished`, `in_progress`, `searching_a_group`,
///   `waiting_for_correction`…
/// - `validated` : `true` réussi, `false` échoué, `null` pas encore noté.
/// - `finalMark` : `null` tant que le projet n'est pas noté.
@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class ProjectUserDto {
  const ProjectUserDto({
    required this.status,
    required this.project,
    required this.cursusIds,
    this.validated,
    this.finalMark,
    this.markedAt,
  });

  final String status;
  final ProjectDto project;

  @JsonKey(defaultValue: [])
  final List<int> cursusIds;

  @JsonKey(name: 'validated?')
  final bool? validated;

  final int? finalMark;
  final DateTime? markedAt;

  factory ProjectUserDto.fromJson(Map<String, dynamic> json) =>
      _$ProjectUserDtoFromJson(json);
}
