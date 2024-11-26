import 'package:dio/dio.dart';

import '../api/ endpoints.dart';
import '../api/api_client.dart';

class UserRepository {
  final ApiClient _apiClient;

  UserRepository(this._apiClient);

  Future<Map<String, dynamic>> sendOtpToUser(String phoneNumber) async {
    final response = await _apiClient
        .post(Endpoints.stepOne, data: {'phoneNumber': phoneNumber});
    print(response.data);

    return response.data;
  }

  Future<Map<String, dynamic>> verifyOtp(String code) async {
    final response =
        await _apiClient.post(Endpoints.stepTwo, data: {'code': code});
    print(response);
    return response.data;
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    final response = await _apiClient.post(Endpoints.stepThree, data: userData);
    print(response);
    return response.data;
  }

  Future<List<String>> listGender() async {
    final response = await _apiClient.get(Endpoints.gender);
    final List<dynamic> data = response.data;
    return data.cast<String>();
  }

  Future<Map<String, dynamic>> setPassword(
      String password, String phoneNumber) async {
    final response = await _apiClient.post(
      Endpoints.stepFour,
      data: {
        'password': password,
        'phoneNumber': phoneNumber,
      },

    );
    return response.data;
  }

  Future<Map<String, dynamic>> loginUser(
      String phoneNumber, String password) async {
    final response = await _apiClient.post(
      Endpoints.login,
      data: {"phoneNumber": phoneNumber, "password": password},
    );

    return response.data;
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    final response = await _apiClient.get(Endpoints.authProfile);
    return response.data;
  }

  Future<Map<String, dynamic>> updateUserProfile(
      Map<String, dynamic> userData) async {
    final response =
        await _apiClient.post(Endpoints.updateProfile, data: userData);
    return response.data;
  }

  Future<Map<String, dynamic>> resetPasswordStepOne(String phoneNumber) async {
    final response =
        await _apiClient.post(Endpoints.resetPasswordStepOne, data: {
      'phoneNumber': phoneNumber,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> resetPasswordStepTwo(String code) async {
    final response = await _apiClient
        .post(Endpoints.resetPasswordStepTwo, data: {'code': code});
    return response.data;
  }

  Future<Map<String, dynamic>> resetPasswordStepFinal(
      String password, String phoneNumber) async {
    final response = await _apiClient.post(Endpoints.resetPasswordStepFinal,
        data: {'password': password, 'phoneNumber': phoneNumber});
    return response.data;
  }

  ///

  Future<Map<String, dynamic>> getfoodType() async {
    final response = await _apiClient.get(Endpoints.foodType,
        options: Options(headers: {"Authorization" : "Bearer  "  }));
        return response.data;
  }




  // Future<String> createUser(String email) async {
  //   final response =
  //       await _apiClient.post(Endpoints.authUser, data: {'email': email});
  //   return response.data.toString();
  // }

  // Future<Map<String, dynamic>> verifyAuthCode(String code) async {
  //   final response = await _apiClient.post(
  //     Endpoints.authCode,
  //     data: {"code": code},
  //   );

  //   return response.data;
  // }

  // Future<User> createUserProfile(Map<String, dynamic> userData) async {
  //   final response = await _apiClient.post(
  //     '${Endpoints.profile}/create',
  //     data: userData,
  //   );
  //   return User.fromJson(response.data);
  // }

  // Future<User> getUserProfile() async {
  //   final response = await _apiClient.get(Endpoints.authProfile);
  //   return User.fromJson(response.data);
  // }

  // Future<Map<String, dynamic>> authenticateWithGoogle(
  //     String email, String avatarUrl) async {
  //   final response = await _apiClient.post(
  //     Endpoints.googleAuth,
  //     data: {
  //       "email": email,
  //       "avatarUrl": avatarUrl,
  //     },
  //   );

  //   return response.data;
  // }

  // Future<void> logoutUser() async {
  //   try {
  //     await _apiClient.post(Endpoints.logout);
  //     // Vous pouvez ajouter ici d'autres opérations de nettoyage si nécessaire
  //   } catch (e) {
  //     // Gérer les erreurs potentielles lors de la déconnexion
  //     print('Erreur lors de la déconnexion : $e');
  //     rethrow;
  //   }
  // }

  // Ajoutez d'autres méthodes liées aux utilisateurs ici
}
