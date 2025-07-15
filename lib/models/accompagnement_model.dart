import 'package:json_annotation/json_annotation.dart';

part 'accompagnement_model.g.dart';

@JsonSerializable()
class AccompagnementModel {
  final String id;
  final int status;
  final bool deleted;
  final String libelle;
  final double price;

  AccompagnementModel({
    this.id = '',
    this.status = 0,
    this.deleted = false,
    this.libelle = '',
    this.price = 0,
  });

  factory AccompagnementModel.fromJson(Map<String, dynamic> json) =>
      _$AccompagnementModelFromJson(json);

  Map<String, dynamic> toJson() => _$AccompagnementModelToJson(this);
}
