// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectUserDto _$ProjectUserDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ProjectUserDto',
      json,
      ($checkedConvert) {
        final val = ProjectUserDto(
          status: $checkedConvert('status', (v) => v as String),
          project: $checkedConvert(
            'project',
            (v) => ProjectDto.fromJson(v as Map<String, dynamic>),
          ),
          cursusIds: $checkedConvert(
            'cursus_ids',
            (v) =>
                (v as List<dynamic>?)
                    ?.map((e) => (e as num).toInt())
                    .toList() ??
                [],
          ),
          validated: $checkedConvert('validated?', (v) => v as bool?),
          finalMark: $checkedConvert('final_mark', (v) => (v as num?)?.toInt()),
          markedAt: $checkedConvert(
            'marked_at',
            (v) => v == null ? null : DateTime.parse(v as String),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'cursusIds': 'cursus_ids',
        'validated': 'validated?',
        'finalMark': 'final_mark',
        'markedAt': 'marked_at',
      },
    );
