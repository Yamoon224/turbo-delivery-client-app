import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String? id;
  final String? nom;
  final String? prenoms;
  final String? email;
  @JsonKey(name: 'telephone')
  final String? phoneNumber;
  @JsonKey(name: 'birthDay')
  final String? birthDay;
  final String? gender;
  @JsonKey(name: 'avatarUrl')
  final String? avatarUrl;
  @JsonKey(name: 'dateCreation')
  final DateTime? dateCreation;
  @JsonKey(name: 'dateEdition')
  final DateTime? dateEdition;
  final bool? deleted;
  final int? status;

  UserModel({
    this.id,
    required this.nom,
    required this.prenoms,
    required this.email,
    required this.phoneNumber,
    required this.birthDay,
    required this.gender,
    this.avatarUrl,
    this.dateCreation,
    this.dateEdition,
    this.deleted = false,
    this.status = 1,
  }) {
    // assert(nom != null && nom!.isNotEmpty, 'Le nom est requis');
    // assert(prenoms != null && prenoms!.isNotEmpty, 'Les prénoms sont requis');
    // assert(email != null && email!.isNotEmpty, 'L\'email est requis');
    // assert(phoneNumber != null && phoneNumber!.isNotEmpty,
    //     'Le numéro de téléphone est requis');
  }

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  // Méthode pour créer une copie modifiée
  UserModel copyWith({
    String? id,
    String? nom,
    String? prenoms,
    String? email,
    String? phoneNumber,
    String? birthDay,
    String? gender,
    String? avatarUrl,
    DateTime? dateCreation,
    DateTime? dateEdition,
    bool? deleted,
    int? status,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenoms: prenoms ?? this.prenoms,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      birthDay: birthDay ?? this.birthDay,
      gender: gender ?? this.gender,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      dateCreation: dateCreation ?? this.dateCreation,
      dateEdition: dateEdition ?? this.dateEdition,
      deleted: deleted ?? this.deleted,
      status: status ?? this.status,
    );
  }

  // Méthode pour créer un modèle pour la requête d'inscription
  Map<String, dynamic> toRegistrationJson() {
    return {
      'telephone': phoneNumber,
      'email': email,
      'nom': nom,
      'prenoms': prenoms,
      'birthDay': birthDay,
      'gender': gender,
    }..removeWhere((key, value) => value == null);
  }
}
