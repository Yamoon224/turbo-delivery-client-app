import 'package:json_annotation/json_annotation.dart';
import 'accompagnement_model.dart';
import 'boisson_plat_model.dart';
import 'option_plat_model.dart';
import 'restaurant_model.dart';
import 'dish_type_model.dart';

part 'dish_model.g.dart';

@JsonSerializable()
class DishModel {
  final String id;
  final int status;
  final bool deleted;

  @JsonKey(name: 'dateCreation')
  final DateTime dateCreation;

  @JsonKey(name: 'dateEdition')
  final DateTime dateEdition;

  final String libelle;
  final String description;
  final bool disponible;
  final String cookTime;
  final int price;
  List<BoissonPlatModel> boissonPlat;
  List<AccompagnementModel> accompagnements;
  List<OptionPlatModel> option;

  @JsonKey(name: 'imageUrl')
  final String imageUrl;

  final RestaurantModel restaurant;

  @JsonKey(name: 'collection')
  final DishTypeModel dishType;

  final bool isNew;

  DishModel(
      {required this.id,
      required this.status,
      required this.deleted,
      required this.dateCreation,
      required this.dateEdition,
      required this.libelle,
      required this.description,
      required this.disponible,
      required this.cookTime,
      required this.price,
      required this.imageUrl,
      required this.restaurant,
      required this.dishType,
      this.isNew = false,
      this.boissonPlat = const [],
      this.accompagnements = const [],
      this.option = const []});

  factory DishModel.fromJson(Map<String, dynamic> json) =>
      _$DishModelFromJson(json);

  Map<String, dynamic> toJson() => _$DishModelToJson(this);
}
