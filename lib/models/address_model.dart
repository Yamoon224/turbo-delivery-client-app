import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'address_model.g.dart';

@JsonSerializable()
class AddressModel {
  final String id;
  final int status;
  final bool deleted;

  @JsonKey(name: 'dateCreation')
  final DateTime dateCreation;

  @JsonKey(name: 'dateEdition')
  final DateTime dateEdition;

  final String libelle;
  final String etage;

  @JsonKey(name: 'numeroPorte')
  final String numeroPorte;

  @JsonKey(name: 'infoSupl')
  final String infoSupl;

  @JsonKey(name: 'batName')
  final String batName;

  @JsonKey(name: 'userM')
  final UserModel? user;

  String? position;

  AddressModel({
    this.id = '',
    this.status = 0,
    this.deleted = false,
    DateTime? dateCreation,
    DateTime? dateEdition,
    this.libelle = '',
    this.etage = '',
    this.numeroPorte = '',
    this.infoSupl = '',
    this.batName = '',
    this.user,
    this.position,
  })  : dateCreation = dateCreation ?? DateTime.now(),
        dateEdition = dateEdition ?? DateTime.now();

  factory AddressModel.fromJson(Map<String, dynamic> json) =>
      _$AddressModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddressModelToJson(this);
}
