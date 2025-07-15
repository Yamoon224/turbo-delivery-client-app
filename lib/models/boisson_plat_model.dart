import 'package:json_annotation/json_annotation.dart';

part 'boisson_plat_model.g.dart';

@JsonSerializable()
class BoissonPlatModel {
  final String id;
  final int status;
  final bool deleted;
  final int price;
  final String libelle;
  final double volume;

  BoissonPlatModel({
    this.id = '',
    this.status = 0,
    this.deleted = false,
    this.price = 0,
    this.libelle = '',
    this.volume = 0,
  });

  factory BoissonPlatModel.fromJson(Map<String, dynamic> json) =>
      _$BoissonPlatModelFromJson(json);

  Map<String, dynamic> toJson() => _$BoissonPlatModelToJson(this);
}
