import 'package:json_annotation/json_annotation.dart';

part 'option_valeur_model.g.dart';

@JsonSerializable()
class OptionValeurModel {
  final String id;
  final int status;
  final bool deleted;
  final String valeur;
  final int prixSup;

  OptionValeurModel(
      {this.id = '',
      this.status = 0,
      this.deleted = false,
      this.valeur = '',
      this.prixSup = 0});

  factory OptionValeurModel.fromJson(Map<String, dynamic> json) =>
      _$OptionValeurModelFromJson(json);

  Map<String, dynamic> toJson() => _$OptionValeurModelToJson(this);
}
