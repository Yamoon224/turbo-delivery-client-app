import 'package:json_annotation/json_annotation.dart';

import 'opening_hours_model.dart';
import 'picture_model.dart';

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
  @JsonKey(fromJson: _validateEmail)
  final String email;
  @JsonKey(fromJson: _validatePhone)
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

  @JsonKey(name: 'idLocation')
  final String? idLocation;

  @JsonKey(name: 'isOpen')
  final bool isOpen;

  final String cni;

  final List<PictureModel> pictures;
  final List<OpeningHoursModel> openingHours;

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
    this.idLocation,
    required this.isOpen,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) =>
      _$RestaurantModelFromJson(json);

  Map<String, dynamic> toJson() => _$RestaurantModelToJson(this);

  static String _validatePhone(String phone) {
    if (!RegExp(r'^\+?[0-9]{8,}$').hasMatch(phone)) {
      throw FormatException('Numéro de téléphone invalide');
    }
    return phone;
  }

  static String _validateEmail(String email) {
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      throw FormatException('Adresse email invalide');
    }
    return email;
  }
}
