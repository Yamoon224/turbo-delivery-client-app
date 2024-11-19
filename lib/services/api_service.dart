import '../api/api_client.dart';
import '../providers/user_provider.dart';
import '../repositories/user_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  final UserRepository _userRepository;
  final _storage = const FlutterSecureStorage();

  ApiService(this._userRepository);

  Future<Map<String, dynamic>> getUserOtp(String phoneNumber) async {
    try {
      final response = await _userRepository.sendOtpToUser(phoneNumber);

      return response;
    } catch (e) {
      // Gestion des erreurs
      print('Erreur lors de la récupération du OTP : $e');
      rethrow;
    }
  }

  Future<dynamic> verifyOtp(String code) async {
    dynamic response;
    final UserProvider userProvider = UserProvider();
    response = await _userRepository.verifyOtp(code);
    userProvider.updateUserFromJson(response['user']);
    print(response);
    return response;
  }

  Future<dynamic> createUser(Map<String, dynamic> userData) async {
    dynamic response;

    response = await _userRepository.createUser(userData);
    print(response);
    return response;
  }

  Future<dynamic> setPassword(String password, String phoneNumber) async {
    try {
      final response = await _userRepository.setPassword(password, phoneNumber);

      // Sauvegarde des tokens
      await _storage.write(key: 'authToken', value: response['authToken']);
      await _storage.write(
          key: 'refreshToken', value: response['refreshToken']);

      return response;
    } catch (e) {
      print('Erreur lors de la définition du mot de passe : $e');
      rethrow;
    }
  }

  Future<dynamic> loginUser(String password, String phoneNumber) async {
    try {
      final response = await _userRepository.loginUser(password, phoneNumber);

      // Sauvegarde des tokens avec la bonne clé
      await _storage.write(key: 'authToken', value: response['auhToken']);
      await _storage.write(
          key: 'refreshToken', value: response['refreshToken']);

      // Vérification
      final savedToken = await _storage.read(key: 'authToken');
      print('Token sauvegardé: $savedToken');

      return response;
    } catch (e) {
      print('Erreur lors de la connexion : $e');
      rethrow;
    }
  }

  Future<dynamic> resetPasswordStepOne(String phoneNumber) async {
    try {
      return await _userRepository.resetPasswordStepOne(phoneNumber);
    } catch (e) {
      print('Erreur lors de la réinitialisation du mot de passe : $e');
      rethrow;
    }
  }

  Future<dynamic> resetPasswordStepTwo(String code) async {
    try {
      return await _userRepository.resetPasswordStepTwo(code);
    } catch (e) {
      print('Erreur lors de la réinitialisation du mot de passe : $e');
      rethrow;
    }
  }

  Future<dynamic> resetPasswordStepFinal(
      String password, String phoneNumber) async {
    try {
      return await _userRepository.resetPasswordStepFinal(
          password, phoneNumber);
    } catch (e) {
      print('Erreur lors de la réinitialisation du mot de passe : $e');
      rethrow;
    }
  }

  Future<List<String>> listGender() async {
    return await _userRepository.listGender();
  }

  // Récupère le profil de l'utilisateur
  // Future<User> getUserProfile() async {
  //   try {
  //     return await _userRepository.getUserProfile();
  //   } catch (e) {
  //     // Gestion des erreurs
  //     print('Erreur lors de la récupération du profil utilisateur : $e');
  //     rethrow;
  //   }
  // }

  // Crée un nouvel utilisateur
  // Future<String> createUser(String email) async {
  //   try {
  //     return await _userRepository.createUser(email);
  //   } catch (e) {
  //     print('Erreur lors de la création de l\'utilisateur : $e');
  //     rethrow;
  //   }
  // }

  // // Crée le profil de l'utilisateur
  // Future<User> createUserProfile(Map<String, dynamic> userData) async {
  //   try {
  //     return await _userRepository.createUserProfile(userData);
  //   } catch (e) {
  //     print('Erreur lors de la création du profil utilisateur : $e');
  //     rethrow;
  //   }
  // }

  // Ajoutez d'autres méthodes de service ici
}
