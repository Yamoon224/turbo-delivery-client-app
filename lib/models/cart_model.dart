import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';
import 'cart_item_model.dart';

part 'cart_model.g.dart';

@JsonSerializable()
class CartModel {
  final String id;
  final int status;
  final bool deleted;

  @JsonKey(name: 'dateCreation')
  final DateTime dateCreation;

  @JsonKey(name: 'dateEdition')
  final DateTime dateEdition;

  @JsonKey(name: 'userM')
  final UserModel user;

  @JsonKey(name: 'cartItemMs')
  final List<CartItemModel> cartItems;

  CartModel({
    required this.id,
    required this.status,
    required this.deleted,
    required this.dateCreation,
    required this.dateEdition,
    required this.user,
    required this.cartItems,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) =>
      _$CartModelFromJson(json);

  Map<String, dynamic> toJson() => _$CartModelToJson(this);
}
