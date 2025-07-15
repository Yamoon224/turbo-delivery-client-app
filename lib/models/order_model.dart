import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';
import 'order_item_model.dart';
import 'address_model.dart';

part 'order_model.g.dart';

@JsonSerializable()
class OrderModel {
  final String? id;
  final int? status;
  final bool? deleted;

  @JsonKey(name: 'dateCreation')
  final DateTime? dateCreation;

  @JsonKey(name: 'dateEdition')
  final DateTime? dateEdition;

  @JsonKey(name: 'totalAmount')
  final int? totalAmount;

  @JsonKey(name: 'userM')
  final UserModel? user;

  @JsonKey(name: 'orderState')
  final String? orderState;

  @JsonKey(name: 'orderItemM')
  final List<OrderItemModel>? orderItems;

  @JsonKey(name: 'adresseM')
  final AddressModel? address;

  @JsonKey(name: 'recipientName')
  final String? recipientName;

  @JsonKey(name: 'recipientPhone')
  final String? recipientPhone;

  @JsonKey(name: 'paymentMethod')
  final String? paymentMethod;

  @JsonKey(name: 'deliveryFee')
  final int? deliveryFee;

  @JsonKey(name: 'serviceFee')
  final int? serviceFee;

  OrderModel(
      {this.id,
      this.status,
      this.deleted,
      this.dateCreation,
      this.dateEdition,
      this.totalAmount,
      this.user,
      this.orderState,
      this.orderItems,
      this.address,
      this.recipientName,
      this.recipientPhone,
      this.paymentMethod,
      this.deliveryFee,
      this.serviceFee});

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderModelToJson(this);
}
