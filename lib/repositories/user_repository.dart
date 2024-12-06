import 'package:dio/dio.dart';
import 'package:turbodeliveryclient/services/storage_service.dart';

import '../api/ endpoints.dart';
import '../api/api_client.dart';
import '../models/address_model.dart';
import '../models/cart_item_model.dart';
import '../models/recipient_model.dart';

class UserRepository {
  final ApiClient _apiClient;
  final storageService = StorageService();

  UserRepository(this._apiClient);

  Future<Map<String, dynamic>> sendOtpToUser(String phoneNumber) async {
    print(phoneNumber);
    final response = await _apiClient
        .post(Endpoints.stepOne, data: {"phoneNumber": phoneNumber});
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
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.authProfile,
        options: Options(headers: {"Authorization": "Bearer $token"}));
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

  //C.RESTAURANT
  Future<List> getfoodType() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.foodType,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    List data = response.data as List;
    return data;
  }

  Future<List> getAllFood() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getAllFood,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    final data = response.data["_embedded"]["platModelList"];
    return data;
  }

  Future<List> getFoodByRestaurant(String id) async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(
        "${Endpoints.getFoodByRestaurant}/$id",
        options: Options(headers: {"Authorization": "Bearer $token"}));
    final data = response.data["_embedded"] == null
        ? []
        : response.data["_embedded"]["platModelList"];
    return data;
  }

  Future<List> filterFood() async {
    try {
      final token = await storageService.getToken();

      final response = await _apiClient.get(
        Endpoints.filterFood,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      return response.data;
    } catch (e) {
      print('Erreur lors de la récupération des restaurants : $e');
      rethrow;
    }
  }

  Future<List> getListOfRestaurants() async {
    try {
      final token = await storageService.getToken();

      final response = await _apiClient.get(
        Endpoints.listResto,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data["content"];
      return data;
    } catch (e) {
      print('Erreur lors de la récupération des restaurants : $e');
      rethrow;
    }
  }

  Future<List<dynamic>> searchRestaurant(String query) async {
    try {
      final response = await _apiClient.post(Endpoints.searchResto, data: {
        'query': query,
      });
      return response.data;
    } catch (e) {
      print('Erreur lors de la recherche de restaurants : $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addToCart(CartItemModel cartData) async {
    print(cartData.quantity);
    final data = {
      "cartItemForms": [
        {
          "productId": cartData.productId,
          "quantity": cartData.quantity,
          "itemType": cartData.itemType
        }
      ]
    };
    final token = await storageService.getToken();
    final response = await _apiClient.post(Endpoints.addToCart,
        data: data,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }

  Future<void> updateCart(String cartItemId) async {
    final token = await storageService.getToken();
    await _apiClient.get("${Endpoints.updateCart}/$cartItemId/DECR",
        options: Options(headers: {"Authorization": "Bearer $token"}));
  }

  Future<Map<String, dynamic>> getCart() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getCart,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }

  Future<List> getAddressEnums() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getAddressEnums,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }

  Future<Map<String, dynamic>> addAddress(AddressModel addressData) async {
    final data = {
      "libelle": addressData.libelle,
      "etage": addressData.etage,
      "numeroPorte": addressData.numeroPorte,
      "batName": addressData.batName,
      "infoSupl": addressData.infoSupl,
    };
    final token = await storageService.getToken();
    final response = await _apiClient.post(Endpoints.addAddress,
        data: data,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }

  Future<Map<String, dynamic>> addRecipient(
      RecipientModel recipientData) async {
    final data = {
      "nom": recipientData.name,
      "phoneNumber": recipientData.phoneNumber,
    };
    final token = await storageService.getToken();
    final response = await _apiClient.post(Endpoints.addRecipient,
        data: data,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }

  Future<List<dynamic>> getRecipients() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getRecipients,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }

  Future<List<String>> getPayMethodEnums() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.payMethodEnums,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    final data = response.data;
    return data.cast<String>();
  }

  Future<Map<String, dynamic>> createOrder(
      Map<String, dynamic> orderData) async {
    final token = await storageService.getToken();
    final response = await _apiClient.post(Endpoints.createOrder,
        data: orderData,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    print(response.data);
    return response.data;
  }

  Future<List<dynamic>> getAddresses() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getAddress,
        options: Options(headers: {"Authorization": "Bearer $token"}));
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
