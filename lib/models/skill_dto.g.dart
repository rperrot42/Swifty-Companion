// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SkillDto _$SkillDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SkillDto', json, ($checkedConvert) {
      final val = SkillDto(
        name: $checkedConvert('name', (v) => v as String),
        level: $checkedConvert('level', (v) => (v as num).toDouble()),
      );
      return val;
    });
