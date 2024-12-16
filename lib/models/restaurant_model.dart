import 'package:json_annotation/json_annotation.dart';

part 'restaurant_model.g.dart';

@JsonSerializable()
class RestaurantModel {
  final String id;
  final int status;
  final bool deleted;

  @JsonKey(name: 'dateCreation')
  final DateTime dateCreation;

  @JsonKey(name: 'dateEdition')
  final DateTime dateEdition;

  @JsonKey(name: 'nomEtablissement')
  final String nomEtablissement;

  final String description;
  final String email;
  final String telephone;

  @JsonKey(name: 'codePostal')
  final String codePostal;

  final String commune;
  final String localisation;

  @JsonKey(name: 'siteWeb')
  final String? siteWeb;

  final String? logo;

  @JsonKey(name: 'logo_Url')
  final String? logoUrl;

  @JsonKey(name: 'dateService')
  final DateTime dateService;

  @JsonKey(name: 'documentUrl')
  final String? documentUrl;

  final String cni;

  final List<String> pictures;
  final List<String> openingHours;

  RestaurantModel({
    required this.id,
    required this.status,
    required this.deleted,
    required this.dateCreation,
    required this.dateEdition,
    required this.nomEtablissement,
    required this.description,
    required this.email,
    required this.telephone,
    required this.codePostal,
    required this.commune,
    required this.localisation,
    this.siteWeb,
    this.logo,
    this.logoUrl,
    required this.dateService,
    this.documentUrl,
    required this.cni,
    required this.pictures,
    required this.openingHours,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) =>
      _$RestaurantModelFromJson(json);

  Map<String, dynamic> toJson() => _$RestaurantModelToJson(this);
}
