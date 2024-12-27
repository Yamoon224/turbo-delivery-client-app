// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'option_plat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OptionPlatModel _$OptionPlatModelFromJson(Map<String, dynamic> json) =>
    OptionPlatModel(
      id: json['id'] as String,
      status: (json['status'] as num).toInt(),
      deleted: json['deleted'] as bool,
      libelle: json['libelle'] as String,
      maxSelection: (json['maxSelection'] as num).toInt(),
      optionValeurs: (json['optionValeurs'] as List<dynamic>)
          .map((e) => OptionValeurModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$OptionPlatModelToJson(OptionPlatModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'libelle': instance.libelle,
      'maxSelection': instance.maxSelection,
      'optionValeurs': instance.optionValeurs,
    };
