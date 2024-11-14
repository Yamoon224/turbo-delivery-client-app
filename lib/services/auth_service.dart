// import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// import '../repositories/user_repository.dart';

// class AuthService {
//   final UserRepository _userRepository;
//   final FlutterSecureStorage _storage = const FlutterSecureStorage();

//   AuthService(this._userRepository);

//   // Vérifie le code d'authentification
//   Future<Map<String, dynamic>> verifyAuthCode(String code) async {
//     try {
//       final result = await _userRepository.verifyAuthCode(code);
//       if (result['accessToken'] != null && result['refreshToken'] != null) {
//         // Enregistrement des tokens pour la première fois
//         await _storage.write(key: 'accessToken', value: result['accessToken']);
//         await _storage.write(
//             key: 'refreshToken', value: result['refreshToken']);
//       }
//       if (result['code'] == 'C11' &&
//           result['message'] == 'code saisi incorrecte') {
//         throw Exception('Code d\'authentification incorrect');
//       }
//       return result;
//     } catch (e) {
//       print('Erreur lors de la vérification du code d\'authentification : $e');
//       rethrow;
//     }
//   }

//   // Nouvelle fonction pour l'authentification Google
//   Future<Map<String, dynamic>> authenticateWithGoogle(
//       String email, String avatarUrl) async {
//     try {
//       final result =
//           await _userRepository.authenticateWithGoogle(email, avatarUrl);
//       if (result['accessToken'] != null && result['refreshToken'] != null) {
//         await _storage.write(key: 'accessToken', value: result['accessToken']);
//         await _storage.write(
//             key: 'refreshToken', value: result['refreshToken']);
//       }
//       return result;
//     } catch (e) {
//       print('Erreur lors de l\'authentification Google : $e');
//       rethrow;
//     }
//   }
// }
