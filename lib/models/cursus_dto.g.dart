// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cursus_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CursusDto _$CursusDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CursusDto', json, ($checkedConvert) {
      final val = CursusDto(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
        name: $checkedConvert('name', (v) => v as String),
        slug: $checkedConvert('slug', (v) => v as String),
        kind: $checkedConvert('kind', (v) => v as String?),
      );
      return val;
    });
