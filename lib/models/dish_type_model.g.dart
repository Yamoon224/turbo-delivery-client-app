// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dish_type_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DishTypeModel _$DishTypeModelFromJson(Map<String, dynamic> json) =>
    DishTypeModel(
          id: json['id'] as String,
          status: (json['status'] as num).toInt(),
          deleted: json['deleted'] as bool,
          dateCreation: DateTime.parse(json['dateCreation'] as String),
          dateEdition: DateTime.parse(json['dateEdition'] as String),
          libelle: json['libelle'] as String,
          description: json['description'] as String,
          picture: json['picture'] as String?,
          pictureUrl: json['pictureUrl'] as String?,
    );

Map<String, dynamic> _$DishTypeModelToJson(DishTypeModel instance) =>
    <String, dynamic>{
          'id': instance.id,
          'status': instance.status,
          'deleted': instance.deleted,
          'dateCreation': instance.dateCreation.toIso8601String(),
          'dateEdition': instance.dateEdition.toIso8601String(),
          'libelle': instance.libelle,
          'description': instance.description,
          'picture': instance.picture,
          'pictureUrl': instance.pictureUrl,
    };