// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
      id: json['id'] as String?,
      nom: json['nom'] as String?,
      prenoms: json['prenoms'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['telephone'] as String?,
      birthDay: json['birthDay'] as String?,
      gender: json['gender'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.parse(json['dateCreation'] as String),
      dateEdition: json['dateEdition'] == null
          ? null
          : DateTime.parse(json['dateEdition'] as String),
      deleted: json['deleted'] as bool? ?? false,
      status: (json['status'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
      'id': instance.id,
      'nom': instance.nom,
      'prenoms': instance.prenoms,
      'email': instance.email,
      'telephone': instance.phoneNumber,
      'birthDay': instance.birthDay,
      'gender': instance.gender,
      'avatarUrl': instance.avatarUrl,
      'dateCreation': instance.dateCreation?.toIso8601String(),
      'dateEdition': instance.dateEdition?.toIso8601String(),
      'deleted': instance.deleted,
      'status': instance.status,
    };
