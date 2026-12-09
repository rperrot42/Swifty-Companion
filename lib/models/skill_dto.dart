import 'package:json_annotation/json_annotation.dart';
part 'skill_dto.g.dart';

@JsonSerializable(
  fieldRename: FieldRename.snake, // finalMark ↔ final_mark, automatiquement
  createToJson: false, // on ne fait que lire le JSON
  checked: true, // erreurs claires (voir plus bas)
)
class SkillDto {
  const SkillDto({required this.name, required this.level});

  final String name;
  final double level; // 7 ou 7.42 dans le JSON : converti en double

  factory SkillDto.fromJson(Map<String, dynamic> json) =>
      _$SkillDtoFromJson(json);
}
