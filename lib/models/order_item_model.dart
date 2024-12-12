import 'package:json_annotation/json_annotation.dart';

part 'order_item_model.g.dart';

@JsonSerializable()
class OrderItemModel {
  final String? id;
  final int? status;
  final bool? deleted;

  @JsonKey(name: 'dateCreation')
  final DateTime? dateCreation;

  @JsonKey(name: 'dateEdition')
  final DateTime? dateEdition;

  final int? price;
  final int? quantity;

  @JsonKey(name: 'platId')
  final String? platId;

  OrderItemModel({
    this.id,
    this.status,
    this.deleted,
    this.dateCreation,
    this.dateEdition,
    this.price,
    this.quantity,
    this.platId,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderItemModelToJson(this);
}
