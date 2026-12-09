// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDto _$UserDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'UserDto',
  json,
  ($checkedConvert) {
    final val = UserDto(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      login: $checkedConvert('login', (v) => v as String),
      wallet: $checkedConvert('wallet', (v) => (v as num).toInt()),
      correctionPoint: $checkedConvert(
        'correction_point',
        (v) => (v as num).toInt(),
      ),
      cursusUsers: $checkedConvert(
        'cursus_users',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => CursusUserDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      ),
      projectsUsers: $checkedConvert(
        'projects_users',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => ProjectUserDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      ),
      email: $checkedConvert('email', (v) => v as String?),
      displayname: $checkedConvert('displayname', (v) => v as String?),
      phone: $checkedConvert('phone', (v) => v as String?),
      location: $checkedConvert('location', (v) => v as String?),
      kind: $checkedConvert('kind', (v) => v as String?),
      image: $checkedConvert(
        'image',
        (v) => v == null ? null : ImageDto.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'correctionPoint': 'correction_point',
    'cursusUsers': 'cursus_users',
    'projectsUsers': 'projects_users',
  },
);
