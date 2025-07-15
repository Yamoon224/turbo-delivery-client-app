// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'boisson_plat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BoissonPlatModel _$BoissonPlatModelFromJson(Map<String, dynamic> json) =>
    BoissonPlatModel(
      id: json['id'] as String? ?? '',
      status: (json['status'] as num?)?.toInt() ?? 0,
      deleted: json['deleted'] as bool? ?? false,
      price: (json['price'] as num?)?.toInt() ?? 0,
      libelle: json['libelle'] as String? ?? '',
      volume: (json['volume'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$BoissonPlatModelToJson(BoissonPlatModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'price': instance.price,
      'libelle': instance.libelle,
      'volume': instance.volume,
    };
