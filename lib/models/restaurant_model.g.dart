// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restaurant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RestaurantModel _$RestaurantModelFromJson(Map<String, dynamic> json) =>
    RestaurantModel(
          id: json['id'] as String,
          status: (json['status'] as num).toInt(),
          deleted: json['deleted'] as bool,
          dateCreation: DateTime.parse(json['dateCreation'] as String),
          dateEdition: DateTime.parse(json['dateEdition'] as String),
          nomEtablissement: json['nomEtablissement'] as String,
          description: json['description'] as String,
          email: RestaurantModel._validateEmail(json['email'] as String),
          telephone: RestaurantModel._validatePhone(json['telephone'] as String),
          codePostal: json['codePostal'] as String,
          commune: json['commune'] as String,
          localisation: json['localisation'] as String,
          siteWeb: json['siteWeb'] as String?,
          logo: json['logo'] as String?,
          logoUrl: json['logo_Url'] as String?,
          dateService: DateTime.parse(json['dateService'] as String),
          documentUrl: json['documentUrl'] as String?,
          cni: json['cni'] as String,
          pictures: (json['pictures'] as List<dynamic>)
              .map((e) => PictureModel.fromJson(e as Map<String, dynamic>))
              .toList(),
          openingHours: (json['openingHours'] as List<dynamic>)
              .map((e) => OpeningHoursModel.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$RestaurantModelToJson(RestaurantModel instance) =>
    <String, dynamic>{
          'id': instance.id,
          'status': instance.status,
          'deleted': instance.deleted,
          'dateCreation': instance.dateCreation.toIso8601String(),
          'dateEdition': instance.dateEdition.toIso8601String(),
          'nomEtablissement': instance.nomEtablissement,
          'description': instance.description,
          'email': instance.email,
          'telephone': instance.telephone,
          'codePostal': instance.codePostal,
          'commune': instance.commune,
          'localisation': instance.localisation,
          'siteWeb': instance.siteWeb,
          'logo': instance.logo,
          'logo_Url': instance.logoUrl,
          'dateService': instance.dateService.toIso8601String(),
          'documentUrl': instance.documentUrl,
          'cni': instance.cni,
          'pictures': instance.pictures,
          'openingHours': instance.openingHours,
    };