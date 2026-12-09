import 'package:json_annotation/json_annotation.dart';

import 'cursus_user_dto.dart';
import 'image_dto.dart';
import 'project_user_dto.dart';

part 'user_dto.g.dart';

/// Le profil renvoyé par `GET /v2/users/:login`.
@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class UserDto {
  const UserDto({
    required this.id,
    required this.login,
    required this.wallet,
    required this.correctionPoint,
    required this.cursusUsers,
    required this.projectsUsers,
    this.email,
    this.displayname,
    this.phone,
    this.location,
    this.kind,
    this.image,
  });

  final int id;
  final String login;
  final int wallet;
  final int correctionPoint;

  @JsonKey(defaultValue: [])
  final List<CursusUserDto> cursusUsers;

  @JsonKey(defaultValue: [])
  final List<ProjectUserDto> projectsUsers;

  final String? email;
  final String? displayname;

  /// Peut valoir "hidden" selon les réglages de confidentialité.
  final String? phone;

  /// `null` quand l'étudiant n'est connecté sur aucun poste.
  final String? location;

  final String? kind;
  final ImageDto? image;

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);
}
