import 'package:json_annotation/json_annotation.dart';

part 'cursus_dto.g.dart';

/// Un cursus de 42 : `c-piscine` (kind `piscine`), `42cursus` (kind `main`)…
@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class CursusDto {
  const CursusDto({
    required this.id,
    required this.name,
    required this.slug,
    this.kind,
  });

  final int id;
  final String name;
  final String slug;
  final String? kind;

  factory CursusDto.fromJson(Map<String, dynamic> json) =>
      _$CursusDtoFromJson(json);
}
