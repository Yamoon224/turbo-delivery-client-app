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
  final String? optionId;
  final String? optionValue;
  final String? drinkId;
  final String? accompId;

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
    this.optionId,
    this.optionValue,
    this.drinkId,
    this.accompId,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) =>
      _$CartItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$CartItemModelToJson(this);

  void attachDish(DishModel dish) {
    this.dish = dish;
  }

  CartItemModel copyWith({
    String? id,
    int? status,
    bool? deleted,
    DateTime? dateCreation,
    DateTime? dateEdition,
    String? productId,
    int? quantity,
    int? productPrice,
    int? totalAmount,
    String? itemType,
    DishModel? dish,
    String? optionId,
    String? optionValue,
    String? drinkId,
    String? accompId,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      status: status ?? this.status,
      deleted: deleted ?? this.deleted,
      dateCreation: dateCreation ?? this.dateCreation,
      dateEdition: dateEdition ?? this.dateEdition,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      productPrice: productPrice ?? this.productPrice,
      totalAmount: totalAmount ?? this.totalAmount,
      itemType: itemType ?? this.itemType,
      dish: dish ?? this.dish,
      optionId: optionId ?? this.optionId,
      optionValue: optionValue ?? this.optionValue,
      drinkId: drinkId ?? this.drinkId,
      accompId: accompId ?? this.accompId,
    );
  }
}
