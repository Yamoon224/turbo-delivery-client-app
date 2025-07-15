// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accompagnement_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccompagnementModel _$AccompagnementModelFromJson(Map<String, dynamic> json) =>
    AccompagnementModel(
      id: json['id'] as String? ?? '',
      status: (json['status'] as num?)?.toInt() ?? 0,
      deleted: json['deleted'] as bool? ?? false,
      libelle: json['libelle'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$AccompagnementModelToJson(
        AccompagnementModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'libelle': instance.libelle,
      'price': instance.price,
    };
