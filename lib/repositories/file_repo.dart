import '../api/ endpoints.dart';

String extractFileName(String filePath) {
  // Vérifie si le chemin est non vide et valide
  if (filePath.isEmpty) {
    throw ArgumentError("Le chemin du fichier ne peut pas être vide.");
  }

  // Retourne le dernier segment après le dernier "/"
  return filePath.split('/').last;
}

String getLogoPath(Map<String, dynamic> restaurant) {
  final String logo = restaurant["logo"] ?? "assets/icons/icon768.png"; // Récupère le logo ou une chaîne vide par défaut
  if (logo.isEmpty) {
    throw ArgumentError("Le champ 'logo' est manquant ou vide dans l'objet restaurant.");
  }

  final String fileName = extractFileName(logo);
  return Endpoints.baseUrlFileServe + fileName;
}
/*
  String extractFileName(String? path) {
    if (path == null || path.isEmpty) return '';

    // Gère les chemins avec \ ou /
    final normalizedPath = path.replaceAll('\\', '/');

    // Extrait le dernier segment après le dernier /
    final segments = normalizedPath.split('/');
    if (segments.isEmpty) return '';

    return segments.last;
  }
*/