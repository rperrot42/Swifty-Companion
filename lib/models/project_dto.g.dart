// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDto _$ProjectDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProjectDto', json, ($checkedConvert) {
      final val = ProjectDto(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
        name: $checkedConvert('name', (v) => v as String),
        slug: $checkedConvert('slug', (v) => v as String),
        parentId: $checkedConvert('parent_id', (v) => (v as num?)?.toInt()),
      );
      return val;
    }, fieldKeyMap: const {'parentId': 'parent_id'});
