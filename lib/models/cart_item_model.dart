import 'package:json_annotation/json_annotation.dart';

import 'dish_model.dart';

part 'cart_item_model.g.dart';

@JsonSerializable()
class CartItemModel {
  final String? id;
  final int? status;
  final bool? deleted;

  @JsonKey(name: 'dateCreation')
  final DateTime? dateCreation;

  @JsonKey(name: 'dateEdition')
  final DateTime? dateEdition;

  @JsonKey(name: 'productId')
  final String? productId;

  final int? quantity;

  @JsonKey(name: 'productPrice')
  final int? productPrice;

  @JsonKey(name: 'totalAmount')
  final int? totalAmount;

  @JsonKey(name: 'itemType')
  final String? itemType;

  DishModel? dish;

  CartItemModel({
    this.id,
    this.status,
    this.deleted,
    this.dateCreation,
    this.dateEdition,
    this.productId,
    this.quantity,
    this.productPrice,
    this.totalAmount,
    this.itemType,
    this.dish,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) =>
      _$CartItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$CartItemModelToJson(this);

  void attachDish(DishModel dish) {
    this.dish = dish;
  }
}
