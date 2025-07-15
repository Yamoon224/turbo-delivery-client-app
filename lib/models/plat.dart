// models/plat.dart
class Plat {
  final String id;
  final String nom;
  final double prix;
  final String description;

  Plat({
    required this.id,
    required this.nom,
    required this.prix,
    required this.description,
  });

  factory Plat.fromJson(Map<String, dynamic> json) {
    return Plat(
      id: json['id'],
      nom: json['nom'],
      prix: json['prix'],
      description: json['description'],
    );
  }
}