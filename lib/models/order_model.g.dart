// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => OrderModel(
      id: json['id'] as String?,
      status: (json['status'] as num?)?.toInt(),
      deleted: json['deleted'] as bool?,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.parse(json['dateCreation'] as String),
      dateEdition: json['dateEdition'] == null
          ? null
          : DateTime.parse(json['dateEdition'] as String),
      totalAmount: (json['totalAmount'] as num?)?.toInt(),
      user: json['userM'] == null
          ? null
          : UserModel.fromJson(json['userM'] as Map<String, dynamic>),
      orderState: json['orderState'] as String?,
      orderItems: (json['orderItemM'] as List<dynamic>?)
          ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      address: json['adresseM'] == null
          ? null
          : AddressModel.fromJson(json['adresseM'] as Map<String, dynamic>),
      recipientName: json['recipientName'] as String?,
      recipientPhone: json['recipientPhone'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
      deliveryFee: (json['deliveryFee'] as num?)?.toInt(),
      serviceFee: (json['serviceFee'] as num?)?.toInt(),
    );

Map<String, dynamic> _$OrderModelToJson(OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'deleted': instance.deleted,
      'dateCreation': instance.dateCreation?.toIso8601String(),
      'dateEdition': instance.dateEdition?.toIso8601String(),
      'totalAmount': instance.totalAmount,
      'userM': instance.user,
      'orderState': instance.orderState,
      'orderItemM': instance.orderItems,
      'adresseM': instance.address,
      'recipientName': instance.recipientName,
      'recipientPhone': instance.recipientPhone,
      'paymentMethod': instance.paymentMethod,
      'deliveryFee': instance.deliveryFee,
      'serviceFee': instance.serviceFee,
    };
