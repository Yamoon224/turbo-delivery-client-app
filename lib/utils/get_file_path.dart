import '../api/ endpoints.dart';

String extractFileName(String filePath) {
  // Vérifie si le chemin est non vide et valide
  if (filePath.isEmpty) {
    throw ArgumentError("Le chemin du fichier ne peut pas être vide.");
  }

  // Normalise le chemin en remplaçant les backslashes par des forward slashes
  final normalizedPath = filePath.replaceAll('\\', '/');

  // Trouve l'index du dossier "upload"
  final uploadIndex = normalizedPath.indexOf('/upload/');
  if (uploadIndex == -1) {
    // Si "upload" n'est pas trouvé, retourne les deux derniers segments
    final segments = normalizedPath.split('/');
    if (segments.length >= 2) {
      return '${segments[segments.length - 2]}/${segments.last}';
    }
    return segments.last;
  }

  // Retourne la partie après "upload/"
  return normalizedPath
      .substring(uploadIndex + 8); // 8 est la longueur de '/upload/'
}

String getFilePathResto(String apiPath) {
  final String fileName = extractFileName(apiPath);
  return Endpoints.baseUrlFileServeResto + fileName;
}

String getFilePathCustomer(String apiPath) {
  final String fileName = extractFileName(apiPath);
  return Endpoints.baseUrlFileServeCustomer + fileName;
}

String getFilePathErp(String apiPath) {
  final String fileName = extractFileName(apiPath);
  return Endpoints.baseUrlFileServeErp + fileName;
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
