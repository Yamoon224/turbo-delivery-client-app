// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartItemModel _$CartItemModelFromJson(Map<String, dynamic> json) =>
    CartItemModel(
      id: json['id'] as String?,
      status: (json['status'] as num?)?.toInt(),
      deleted: json['deleted'] as bool?,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.parse(json['dateCreation'] as String),
      dateEdition: json['dateEdition'] == null
          ? null
          : DateTime.parse(json['dateEdition'] as String),
      productId: json['productId'] as String?,
      quantity: (json['quantity'] as num?)?.toInt(),
      productPrice: (json['productPrice'] as num?)?.toInt(),
      totalAmount: (json['totalAmount'] as num?)?.toInt(),
      itemType: json['itemType'] as String?,
      dish: json['dish'] == null
          ? null
          : DishModel.fromJson(json['dish'] as Map<String, dynamic>),
      optionId: json['optionId'] as String?,
      optionValue: json['optionValue'] as String?,
      drinkId: json['drinkId'] as String?,
      accompId: json['accompId'] as String?,
    );

Map<String, dynamic> _$CartItemModelToJson(CartItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'dateCreation': instance.dateCreation?.toIso8601String(),
      'dateEdition': instance.dateEdition?.toIso8601String(),
      'productId': instance.productId,
      'quantity': instance.quantity,
      'productPrice': instance.productPrice,
      'totalAmount': instance.totalAmount,
      'itemType': instance.itemType,
      'optionId': instance.optionId,
      'optionValue': instance.optionValue,
      'drinkId': instance.drinkId,
      'accompId': instance.accompId,
      'dish': instance.dish,
    };
