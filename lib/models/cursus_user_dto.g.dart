// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cursus_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CursusUserDto _$CursusUserDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CursusUserDto', json, ($checkedConvert) {
      final val = CursusUserDto(
        level: $checkedConvert('level', (v) => (v as num).toDouble()),
        cursus: $checkedConvert(
          'cursus',
          (v) => CursusDto.fromJson(v as Map<String, dynamic>),
        ),
        skills: $checkedConvert(
          'skills',
          (v) =>
              (v as List<dynamic>?)
                  ?.map((e) => SkillDto.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              [],
        ),
        grade: $checkedConvert('grade', (v) => v as String?),
        beginAt: $checkedConvert(
          'begin_at',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        endAt: $checkedConvert(
          'end_at',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    }, fieldKeyMap: const {'beginAt': 'begin_at', 'endAt': 'end_at'});
