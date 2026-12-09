import 'package:json_annotation/json_annotation.dart';

import 'cursus_dto.dart';
import 'skill_dto.dart';

part 'cursus_user_dto.g.dart';

/// La progression d'un étudiant dans UN cursus : son niveau et ses skills.
///
/// Le JSON contient aussi une copie de l'utilisateur (`user`) : volontairement
/// non déclarée, elle est ignorée.
@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class CursusUserDto {
  const CursusUserDto({
    required this.level,
    required this.cursus,
    required this.skills,
    this.grade,
    this.beginAt,
    this.endAt,
  });

  final double level;
  final CursusDto cursus;

  @JsonKey(defaultValue: [])
  final List<SkillDto> skills;

  final String? grade;
  final DateTime? beginAt;
  final DateTime? endAt;

  factory CursusUserDto.fromJson(Map<String, dynamic> json) =>
      _$CursusUserDtoFromJson(json);
}
