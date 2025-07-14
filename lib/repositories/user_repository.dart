import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:turbodeliveryclient/services/storage_service.dart';

import '../api/ endpoints.dart';
import '../api/api_client.dart';
import '../models/accompagnement_model.dart';
import '../models/address_model.dart';
import '../models/boisson_plat_model.dart';
import '../models/cart_item_model.dart';
import '../models/dish_model.dart';
import '../models/option_plat_model.dart';
import '../models/order_model.dart';
import '../models/recipient_model.dart';
import '../models/restaurant_model.dart';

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

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final formData = FormData.fromMap({
      if (data['avatarUrl'] != null)
        'avatarUrl': await MultipartFile.fromFile(
          data['avatarUrl'].path,
          filename: data['avatarUrl'].path.split('/').last,
        ),
      if (data['nom'] != null) 'nom': data['nom'],
      if (data['prenoms'] != null) 'prenoms': data['prenoms'],
      if (data['email'] != null) 'email': data['email'],
      if (data['birthDay'] != null) 'birthDay': data['birthDay'],
    });

    final token = await storageService.getToken();
    final response = await _apiClient.post(
      Endpoints.updateProfile,
      data: formData,
      options: Options(headers: {
        'Authorization': 'Bearer $token',
      }),
    );
    print(response.data);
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
    final data = response.data["_embedded"] == null
        ? []
        : response.data["_embedded"]["platModelList"];
    return data;
  }

  Future<DishModel> getFoodDetail(String id) async {
    final token = await storageService.getToken();
    final response = await _apiClient.get("${Endpoints.getFoodDetail}/$id",
        options: Options(headers: {"Authorization": "Bearer $token"}));
    final dish = DishModel.fromJson(response.data["platM"]);
    dish.boissonPlat = (response.data["boissonPlatMs"] as List?)
            ?.map((boissonJson) =>
                BoissonPlatModel.fromJson(boissonJson['boissonModel']))
            .toList() ??
        [];
    dish.accompagnements = (response.data["accompagnementM"] as List?)
            ?.map((accompagnementJson) =>
                AccompagnementModel.fromJson(accompagnementJson))
            .toList() ??
        [];
    dish.option = (response.data["optionPlatM"] as List?)
            ?.map((optionJson) => OptionPlatModel.fromJson(optionJson))
            .toList() ??
        [];

    return dish;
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
/*  Future<List> filterFood() async {
    try {
      final token = await storageService.getToken();

      final response = await _apiClient.post(
        Endpoints.filterFood,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      return response.data;
    } catch (e) {
      print('Erreur lors de la récupération des plats : $e');
      rethrow;
    }
  }*/

  Future<List<DishModel>> filterFood(Map<String, dynamic> filterData) async {
    try {
      final token = await storageService.getToken();
      print('**********STEP FILTE**************R : $token');

      final response = await _apiClient.post(
        Endpoints.filterFood,
        data: filterData,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      return (response.data as List)
          .map((dishJson) => DishModel.fromJson(dishJson))
          .toList();
    } catch (e) {
      print('Erreur lors du filtrage des plats : $e');
      rethrow;
    }
  }

  Future<List<int>> allPrice() async {
    //ApiClient apiClient = ApiClient(baseUrl: "${Endpoints.baseUrlResto}${Endpoints.allPrice}");
    final apiClient = ApiClient(baseUrl: Endpoints.baseUrlResto);
    try {
      print('**********STEP allPrice************** ');

      // final response = await apiClient.get(
      //   Endpoints.allPrice,
      // );
      final response = await apiClient.get(Endpoints.allPrice);
      //return response.data ;
      return response.data.cast<int>();
    } catch (e) {
      print('Erreur lors de la récupération des prices : $e');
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
    final data = {
      "cartItemForms": [
        {
          "productId": cartData.productId,
          "quantity": cartData.quantity,
          "itemType": cartData.itemType,
          //Ajout de la liste des accompagnements
          //Ajout de la liste des options
          "drinkId": cartData.drinkId,
        }
      ]
    };
    print(data);
    final token = await storageService.getToken();
    final response = await _apiClient.post(Endpoints.addToCart,
        data: data,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    print("ppppppppppppppppploic");
    print(response.data);
    return response.data;
  }

  Future<Map<String, dynamic>> getCart() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getCart,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }

  Future<Map<String, dynamic>> clearCart() async {
    print("lildoddjdjdjdjpo3");
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.clearCart,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    print("lildoddjdjdjdjpo");
    print(response.data);
    return response.data;
  }

  Future<List> getAddressEnums() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getAddressEnums,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }
//C.FAV REPO

  Future<void> addFav(String myfavrestoId) async {
    try {
      final token = await storageService.getToken();
      final response = await _apiClient.post(
        Endpoints.addFav,
        data: {'restoId': myfavrestoId},
        options: Options(
            headers: {'Authorization': 'Bearer $token'},
            contentType: Headers.jsonContentType),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Favorite added successfully (potentially log or show success message)
        print('Favorite restaurant with ID: $myfavrestoId added successfully!');
      } else {
        // Handle error response (potentially log or show error message)
        print('Erreur ajout de favori: ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur ajout de $myfavrestoId avec cette erreur : $e');
      rethrow;
    }
  }

  // In user_repository.dart
  Future<List<RestaurantModel>> getListUserFavrepo() async {
    try {
      final token = await storageService.getToken();

      final response = await _apiClient.get(
        Endpoints.userFavList,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = (response.data["favories"] as List)
          .map((dishJson) =>
              RestaurantModel.fromJson(dishJson['restaurantResponse']))
          .toList();

      // Return an empty list if data is null, otherwise return the data
      return data;
    } catch (e) {
      debugPrint('Erreur lors du getListUserFavrepo dans userrepo : $e');
      rethrow;
    }
  }

  Future<void> updateRestoFav(String myfavrestoId, bool satutAddDel) async {
    try {
      final token = await storageService.getToken();
      await _apiClient.get(
        '${Endpoints.deleteRestoreFav}/$myfavrestoId',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
    } catch (e) {
      debugPrint('Erreur lors de la suppression du favori : $e');
      rethrow;
    }
  }

  Future<void> deleteRestoreUserFav(String myfavrestoId) async {
    try {
      final token = await storageService.getToken();
      final response = await _apiClient.get(
        '${Endpoints.deleteRestoreFav}/$myfavrestoId',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('Favori supprimé avec succès : $myfavrestoId');
      } else {
        debugPrint(
            '  $myfavrestoId Erreur lors de la suppression du favori : ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur lors de la suppression du favori : $e');
      rethrow;
    }
  }

  Future<void> updateCart(String cartItemId) async {
    final token = await storageService.getToken();
    await _apiClient.get("${Endpoints.updateCart}/$cartItemId/DECR",
        options: Options(headers: {"Authorization": "Bearer $token"}));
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

  Future<List<OrderModel>> getOrder() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getOrder,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    print("response: ${response.data["_embedded"]["orderMList"]}");
    final data = (response.data["_embedded"]["orderMList"] as List)
        .map((orderJson) => OrderModel.fromJson(orderJson))
        .toList();
    return data;
  }

  Future<Map<String, dynamic>> getOrderDetails(String orderId) async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(
        "${Endpoints.getOrderDetails}/$orderId",
        options: Options(headers: {"Authorization": "Bearer $token"}));
    OrderModel order = OrderModel.fromJson(response.data["order"]);
    List<DishModel> plats = (response.data["plats"] as List)
        .map((platJson) => DishModel.fromJson(platJson))
        .toList();
    final data = {
      'order': order,
      'plats': plats,
    };
    return data;
  }

  Future<List<dynamic>> getAddresses() async {
    final token = await storageService.getToken();
    final response = await _apiClient.get(Endpoints.getAddress,
        options: Options(headers: {"Authorization": "Bearer $token"}));
    return response.data;
  }

  Future<String> getServiceFee() async {
    final apiClient = ApiClient(baseUrl: Endpoints.baseUrlErp);
    final response = await apiClient.get(
      Endpoints.serviceFee,
    );
    return response.data["valeur"];
  }

  Future<Map<String, dynamic>> getDeliveryFee(
      String location, String restoLocation) async {
    final apiClient = ApiClient(baseUrl: Endpoints.baseUrlErp);
    final response = await apiClient.get(
      "${Endpoints.deliveryFee}/$location/$restoLocation",
    );
    return response.data;
  }

  Future<List<BoissonPlatModel>> getRestoDrinks(String restoId) async {
    final response = await _apiClient.get(
      "${Endpoints.getRestoDrink}/$restoId",
    );
    final boissonPlat = (response.data as List)
        .map((drink) => BoissonPlatModel.fromJson(drink))
        .toList();
    return boissonPlat;
  }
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
