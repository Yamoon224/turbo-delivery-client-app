import '../api/ endpoints.dart';

String extractFileName(String filePath) {
  // Vérifie si le chemin est non vide et valide
  if (filePath.isEmpty) {
    throw ArgumentError("Le chemin du fichier ne peut pas être vide.");
  }

  // Retourne le dernier segment après le dernier "/"
  return filePath.split('/').last;
}

String getFilePath(String apiPath) {
  final String fileName = extractFileName(apiPath);
  return Endpoints.baseUrlFileServe + fileName;
}

String getFilePathResto(String apiPath) {
  final String fileName = extractFileName(apiPath);
  return Endpoints.baseUrlFileServeResto + fileName;
}

String getFilePathCustomer(String apiPath) {
  final String fileName = extractFileName(apiPath);
  return Endpoints.baseUrlFileServeCustomer + fileName;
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