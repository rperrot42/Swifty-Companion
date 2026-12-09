// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ImageDto _$ImageDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ImageDto', json, ($checkedConvert) {
      final val = ImageDto(
        link: $checkedConvert('link', (v) => v as String?),
        versions: $checkedConvert(
          'versions',
          (v) => v == null
              ? null
              : ImageVersionsDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

ImageVersionsDto _$ImageVersionsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ImageVersionsDto', json, ($checkedConvert) {
      final val = ImageVersionsDto(
        large: $checkedConvert('large', (v) => v as String?),
        medium: $checkedConvert('medium', (v) => v as String?),
        small: $checkedConvert('small', (v) => v as String?),
        micro: $checkedConvert('micro', (v) => v as String?),
      );
      return val;
    });
