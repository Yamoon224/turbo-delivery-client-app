// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartModel _$CartModelFromJson(Map<String, dynamic> json) => CartModel(
      id: json['id'] as String,
      status: (json['status'] as num).toInt(),
      deleted: json['deleted'] as bool,
      dateCreation: DateTime.parse(json['dateCreation'] as String),
      dateEdition: DateTime.parse(json['dateEdition'] as String),
      user: UserModel.fromJson(json['userM'] as Map<String, dynamic>),
      cartItems: (json['cartItemMs'] as List<dynamic>)
          .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CartModelToJson(CartModel instance) => <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'dateCreation': instance.dateCreation.toIso8601String(),
      'dateEdition': instance.dateEdition.toIso8601String(),
      'userM': instance.user,
      'cartItemMs': instance.cartItems,
    };
