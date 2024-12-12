// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    OrderItemModel(
      id: json['id'] as String?,
      status: (json['status'] as num?)?.toInt(),
      deleted: json['deleted'] as bool?,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.parse(json['dateCreation'] as String),
      dateEdition: json['dateEdition'] == null
          ? null
          : DateTime.parse(json['dateEdition'] as String),
      price: (json['price'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt(),
      platId: json['platId'] as String?,
    );

Map<String, dynamic> _$OrderItemModelToJson(OrderItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'dateCreation': instance.dateCreation?.toIso8601String(),
      'dateEdition': instance.dateEdition?.toIso8601String(),
      'price': instance.price,
      'quantity': instance.quantity,
      'platId': instance.platId,
    };
