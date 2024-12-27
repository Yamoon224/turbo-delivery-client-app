// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'option_valeur_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OptionValeurModel _$OptionValeurModelFromJson(Map<String, dynamic> json) =>
    OptionValeurModel(
      id: json['id'] as String? ?? '',
      status: (json['status'] as num?)?.toInt() ?? 0,
      deleted: json['deleted'] as bool? ?? false,
      valeur: json['valeur'] as String? ?? '',
      prixSup: (json['prixSup'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$OptionValeurModelToJson(OptionValeurModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'valeur': instance.valeur,
      'prixSup': instance.prixSup,
    };
