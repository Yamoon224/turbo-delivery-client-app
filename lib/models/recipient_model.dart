import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'recipient_model.g.dart';

@JsonSerializable()
class RecipientModel {
  final String? id;
  final int? status;
  final bool? deleted;
  @JsonKey(name: 'dateCreation')
  final DateTime? dateCreation;
  @JsonKey(name: 'dateEdition')
  final DateTime? dateEdition;
  final String? name;
  final String? phoneNumber;
  @JsonKey(name: 'userM')
  final UserModel? user;

  RecipientModel({
    this.id,
    this.status,
    this.deleted,
    this.dateCreation,
    this.dateEdition,
    this.name,
    this.phoneNumber,
    this.user,
  });

  factory RecipientModel.fromJson(Map<String, dynamic> json) =>
      _$RecipientModelFromJson(json);

  Map<String, dynamic> toJson() => _$RecipientModelToJson(this);

  RecipientModel copyWith({
    String? id,
    int? status,
    bool? deleted,
    DateTime? dateCreation,
    DateTime? dateEdition,
    String? name,
    String? phoneNumber,
    UserModel? user,
  }) {
    return RecipientModel(
      id: id ?? this.id,
      status: status ?? this.status,
      deleted: deleted ?? this.deleted,
      dateCreation: dateCreation ?? this.dateCreation,
      dateEdition: dateEdition ?? this.dateEdition,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      user: user ?? this.user,
    );
  }

  @override
  String toString() {
    return 'RecipientModel(id: $id, status: $status, deleted: $deleted, dateCreation: $dateCreation, dateEdition: $dateEdition, name: $name, phoneNumber: $phoneNumber, user: $user)';
  }
}
