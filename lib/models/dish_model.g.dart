// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dish_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DishModel _$DishModelFromJson(Map<String, dynamic> json) => DishModel(
      id: json['id'] as String,
      status: (json['status'] as num).toInt(),
      deleted: json['deleted'] as bool,
      dateCreation: DateTime.parse(json['dateCreation'] as String),
      dateEdition: DateTime.parse(json['dateEdition'] as String),
      libelle: json['libelle'] as String,
      description: json['description'] as String,
      disponible: json['disponible'] as bool,
      cookTime: json['cookTime'] as String,
      price: (json['price'] as num).toInt(),
      imageUrl: json['imageUrl'] as String,
      restaurant:
          RestaurantModel.fromJson(json['restaurant'] as Map<String, dynamic>),
      dishType:
          DishTypeModel.fromJson(json['collection'] as Map<String, dynamic>),
      isNew: json['isNew'] as bool? ?? false,
      boissonPlat: (json['boissonPlat'] as List<dynamic>?)
              ?.map((e) => BoissonPlatModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      accompagnements: (json['accompagnements'] as List<dynamic>?)
              ?.map((e) =>
                  AccompagnementModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      option: (json['option'] as List<dynamic>?)
              ?.map((e) => OptionPlatModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$DishModelToJson(DishModel instance) => <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'dateCreation': instance.dateCreation.toIso8601String(),
      'dateEdition': instance.dateEdition.toIso8601String(),
      'libelle': instance.libelle,
      'description': instance.description,
      'disponible': instance.disponible,
      'cookTime': instance.cookTime,
      'price': instance.price,
      'boissonPlat': instance.boissonPlat,
      'accompagnements': instance.accompagnements,
      'option': instance.option,
      'imageUrl': instance.imageUrl,
      'restaurant': instance.restaurant,
      'collection': instance.dishType,
      'isNew': instance.isNew,
    };
