import 'package:json_annotation/json_annotation.dart';

part 'dish_type_model.g.dart';

@JsonSerializable()
class DishTypeModel {
  final String id;
  final int status;
  final bool deleted;

  @JsonKey(name: 'dateCreation')
  final DateTime dateCreation;

  @JsonKey(name: 'dateEdition')
  final DateTime dateEdition;

  final String libelle;
  final String description;
  final String? picture;

  @JsonKey(name: 'pictureUrl')
  final String? pictureUrl;

  DishTypeModel({
    required this.id,
    required this.status,
    required this.deleted,
    required this.dateCreation,
    required this.dateEdition,
    required this.libelle,
    required this.description,
    this.picture,
    this.pictureUrl,
  });

  factory DishTypeModel.fromJson(Map<String, dynamic> json) =>
      _$DishTypeModelFromJson(json);

  Map<String, dynamic> toJson() => _$DishTypeModelToJson(this);
}
