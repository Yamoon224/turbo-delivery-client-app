// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipient_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipientModel _$RecipientModelFromJson(Map<String, dynamic> json) =>
    RecipientModel(
      id: json['id'] as String?,
      status: (json['status'] as num?)?.toInt(),
      deleted: json['deleted'] as bool?,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.parse(json['dateCreation'] as String),
      dateEdition: json['dateEdition'] == null
          ? null
          : DateTime.parse(json['dateEdition'] as String),
      name: json['name'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      user: json['userM'] == null
          ? null
          : UserModel.fromJson(json['userM'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RecipientModelToJson(RecipientModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'dateCreation': instance.dateCreation?.toIso8601String(),
      'dateEdition': instance.dateEdition?.toIso8601String(),
      'name': instance.name,
      'phoneNumber': instance.phoneNumber,
      'userM': instance.user,
    };
