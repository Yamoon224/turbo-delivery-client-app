// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddressModel _$AddressModelFromJson(Map<String, dynamic> json) => AddressModel(
      id: json['id'] as String? ?? '',
      status: (json['status'] as num?)?.toInt() ?? 0,
      deleted: json['deleted'] as bool? ?? false,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.parse(json['dateCreation'] as String),
      dateEdition: json['dateEdition'] == null
          ? null
          : DateTime.parse(json['dateEdition'] as String),
      libelle: json['libelle'] as String? ?? '',
      etage: json['etage'] as String? ?? '',
      numeroPorte: json['numeroPorte'] as String? ?? '',
      infoSupl: json['infoSupl'] as String? ?? '',
      batName: json['batName'] as String? ?? '',
      user: json['userM'] == null
          ? null
          : UserModel.fromJson(json['userM'] as Map<String, dynamic>),
      position: json['position'] as String?,
    );

Map<String, dynamic> _$AddressModelToJson(AddressModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'dateCreation': instance.dateCreation.toIso8601String(),
      'dateEdition': instance.dateEdition.toIso8601String(),
      'libelle': instance.libelle,
      'etage': instance.etage,
      'numeroPorte': instance.numeroPorte,
      'infoSupl': instance.infoSupl,
      'batName': instance.batName,
      'userM': instance.user,
      'position': instance.position,
    };
