import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../models/address_model.dart';
import '../models/boisson_plat_model.dart';
import '../models/cart_item_model.dart';
import '../models/dish_type_model.dart';
import '../models/order_model.dart';
import '../models/recipient_model.dart';
import '../models/restaurant_model.dart';
import '../models/user_model.dart';
import '../providers/cart_provider.dart';
import '../providers/restaurant_provider.dart';
import 'package:flutter/cupertino.dart';

import '../api/api_client.dart';
import '../models/cart_item_model.dart';
import '../models/dish_model.dart';
import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import '../repositories/user_repository.dart';
import '../utils/constants.dart';
import 'storage_service.dart';
import '../models/dish_model.dart';

class ApiService {
  final UserRepository _userRepository;

  final _storageService = StorageService();

  ApiService(
    this._userRepository,
  );

  Future<UserModel> getUserProfile() async {
    final response = await _userRepository.getUserProfile();
    final userProvider =
        Provider.of<UserProvider>(navigatorKey.currentContext!, listen: false);

    userProvider.updateUserFromJson(response);
    return UserModel.fromJson(response);
  }

  Future<Map<String, dynamic>> getUserOtp(String phoneNumber) async {
    try {
      final response = await _userRepository.sendOtpToUser(phoneNumber);

      return response;
    } catch (e) {
      // Gestion des erreurs
      debugPrint('Erreur lors de la récupération du OTP : $e');
      rethrow;
    }
  }

  Future<dynamic> verifyOtp(String code) async {
    dynamic response;
    final userProvider =
        Provider.of<UserProvider>(navigatorKey.currentContext!, listen: false);

    response = await _userRepository.verifyOtp(code);
    userProvider.updateUserFromJson(response['user']);
    debugPrint(response.toString());
    return response;
  }

  Future<dynamic> createUser(Map<String, dynamic> userData) async {
    dynamic response;
    final userProvider =
        Provider.of<UserProvider>(navigatorKey.currentContext!, listen: false);

    response = await _userRepository.createUser(userData);
    userProvider.updateUserFromJson(response);
    return response;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final userProvider =
        Provider.of<UserProvider>(navigatorKey.currentContext!, listen: false);
    final response = await _userRepository.updateProfile(data);
    userProvider.updateUserFromJson(response);
    return response;
  }

  Future<dynamic> setPassword(String password, String phoneNumber) async {
    try {
      final response = await _userRepository.setPassword(password, phoneNumber);

      // Sauvegarde des tokens
      await _storageService.saveToken(response['auhToken']);
      await _storageService.saveRefreshToken(response['refreshToken']);

      return response;
    } catch (e) {
      debugPrint('Erreur lors de la définition du mot de passe : $e');
      rethrow;
    }
  }

  Future<dynamic> loginUser(String phoneNumber, String password) async {
    try {
      final response = await _userRepository.loginUser(phoneNumber, password);
      await _storageService.saveToken(response['auhToken']);
      await _storageService.saveRefreshToken(response['refreshToken']);

      return response;
    } catch (e) {
      debugPrint('Erreur lors de la connexion : $e');
      rethrow;
    }
  }

  Future<dynamic> resetPasswordStepOne(String phoneNumber) async {
    try {
      return await _userRepository.resetPasswordStepOne(phoneNumber);
    } catch (e) {
      debugPrint('Erreur lors de la réinitialisation du mot de passe : $e');
      rethrow;
    }
  }

  Future<dynamic> resetPasswordStepTwo(String code) async {
    try {
      return await _userRepository.resetPasswordStepTwo(code);
    } catch (e) {
      debugPrint('Erreur lors de la réinitialisation du mot de passe : $e');
      rethrow;
    }
  }

  Future<dynamic> resetPasswordStepFinal(
      String password, String phoneNumber) async {
    try {
      return await _userRepository.resetPasswordStepFinal(
          password, phoneNumber);
    } catch (e) {
      debugPrint('Erreur lors de la réinitialisation du mot de passe : $e');
      rethrow;
    }
  }

  Future<List<String>> listGender() async {
    return await _userRepository.listGender();
  }

//RESTAURANTS
  Future<List<DishTypeModel>> getFoodType() async {
    final response = await _userRepository.getfoodType();
    return response
        .map((dishTypeJson) =>
            DishTypeModel.fromJson(dishTypeJson as Map<String, dynamic>))
        .toList();
  }

  /*Future<List> filterFood() async {
    return await _userRepository.filterFood();
  }*/
  Future<List<DishModel>> filterFood(Map<String, dynamic> filterData) async {
    return await _userRepository.filterFood(filterData);
  }

  Future<List<DishModel>> getAllFood() async {
    try {
      final List response = await _userRepository.getAllFood();

      // Conversion de la réponse en liste de DishModel
      final dishes = response
          .map((dishJson) =>
              DishModel.fromJson(dishJson as Map<String, dynamic>))
          .toList();

      return dishes;
    } catch (e) {
      debugPrint('Erreur lors de la récupération des plats : $e');
      rethrow;
    }
  }

  Future<DishModel> getFoodDetail(String id) async {
    return await _userRepository.getFoodDetail(id);
  }

  Future<List> allPrice() async {
    return await _userRepository.allPrice();
  }

  Future<List<RestaurantModel>> getListOfRestaurants() async {
    try {
      final List response = await _userRepository.getListOfRestaurants();

      // Conversion de la réponse en liste de RestaurantModel
      final restaurants = response
          .map((restaurantJson) =>
              RestaurantModel.fromJson(restaurantJson as Map<String, dynamic>))
          .toList();

      // Mise à jour du provider
      final restaurantProvider = Provider.of<RestaurantProvider>(
          navigatorKey.currentContext!,
          listen: false);
      restaurantProvider.updateRestaurants(restaurants);

      return restaurants;
    } catch (e) {
      debugPrint('Erreur lors de la récupération des restaurants : $e');
      rethrow;
    }
  }

  Future<List<DishModel>> getFoodByRestaurant(String id) async {
    try {
      final List response = await _userRepository.getFoodByRestaurant(id);
      // Conversion de la réponse en liste de DishModel
      final dishes = response
          .map((dishJson) =>
              DishModel.fromJson(dishJson as Map<String, dynamic>))
          .toList();

      return dishes;
    } catch (e) {
      debugPrint('Erreur lors de la récupération des plats : $e');
      rethrow;
    }
  }

  Future<List> searchRestaurant() async {
    return await _userRepository.getListOfRestaurants();
  }

  Future<Map<String, dynamic>> addToCart(CartItemModel cartItem) async {
    dynamic response;
    final CartProvider cartProvider = CartProvider();
    try {
      response = await _userRepository.addToCart(cartItem);
      cartProvider.updateCartFromJson(response);
      return response;
    } catch (e) {
      debugPrint('Erreur lors de l\'ajout au panier : $e');
      rethrow;
    }
  }

  Future<void> updateCart(String cartItemId) async {
    try {
      _userRepository.updateCart(cartItemId);
    } catch (e) {
      debugPrint('Erreur lors de la mise à jour du panier : $e');
      rethrow;
    }
  }

  Future<CartItemModel> getCart() async {
    final response = await _userRepository.getCart();
    final cartProvider =
        Provider.of<CartProvider>(navigatorKey.currentContext!, listen: false);
    cartProvider.updateCartFromJson(response);
    return CartItemModel.fromJson(response);
  }

  Future<void> clearCart() async {
    final response = await _userRepository.clearCart();

    final cartProvider =
        Provider.of<CartProvider>(navigatorKey.currentContext!, listen: false);
    cartProvider.clearCart();
  }

  Future<List> getAddressEnums() async {
    return await _userRepository.getAddressEnums();
  }

  Future<AddressModel> addAddress(AddressModel addressData) async {
    final response = await _userRepository.addAddress(addressData);
    return AddressModel.fromJson(response);
  }

  Future<List<AddressModel>> getAddresses() async {
    final response = await _userRepository.getAddresses();
    return response
        .map((addressJson) => AddressModel.fromJson(addressJson))
        .toList();
  }

  Future<RecipientModel> addRecipient(RecipientModel recipientData) async {
    final response = await _userRepository.addRecipient(recipientData);
    return RecipientModel.fromJson(response);
  }

  Future<List<RecipientModel>> getRecipients() async {
    final response = await _userRepository.getRecipients();
    return response
        .map((recipientJson) => RecipientModel.fromJson(recipientJson))
        .toList();
  }

  Future<List<String>> getPayMethodEnums() async {
    return await _userRepository.getPayMethodEnums();
  }

  Future<Map<String, dynamic>> createOrder(
      Map<String, dynamic> orderData) async {
    return await _userRepository.createOrder(orderData);
  }

  Future<List<OrderModel>> getOrder() async {
    print("getOrder");
    final response = await _userRepository.getOrder();
    print("response: $response");
    return response;
  }

  Future<Map<String, dynamic>> getOrderDetails(String orderId) async {
    return await _userRepository.getOrderDetails(orderId);
  }

  /*
  Future<List> getListOfRestaurants() async {
    return await _userRepository.getListOfRestaurants();
  }

  Future<List> searchRestaurant() async {
    return await _userRepository.getListOfRestaurants();
  }
*/

  //C.FAV SERVICE
  Future<List<RestaurantModel>> getListUserFavapi() async {
    try {
      final response = await _userRepository.getListUserFavrepo();
      return response;
    } catch (error) {
      print("Erreur lors du get liste de user fav : $error");
      return [];
    }
  }

  Future<List<dynamic>> updateRestoFav(
      String myfavrestoId, bool satutAddDel) async {
    await _userRepository.updateRestoFav(myfavrestoId, satutAddDel);
    return [];
  }

  Future<List<dynamic>> deleteRestoreUserFav(String myfavrestoId) async {
    await _userRepository.deleteRestoreUserFav(myfavrestoId);
    return [];
  }

  Future<List<dynamic>> addFav(String myfavrestoId) async {
    try {
      await _userRepository.addFav(myfavrestoId);
      return [myfavrestoId];
    } catch (error) {
      print("Error adding favorite: $myfavrestoId, ${[
        myfavrestoId
      ]}  et  $error");

      return [];
    }
  }

  Future<String> getServiceFee() async {
    return await _userRepository.getServiceFee();
  }

  Future<Map<String, dynamic>> getDeliveryFee(
      String location, String restoLocation) async {
    return await _userRepository.getDeliveryFee(location, restoLocation);
  }

  Future<List<BoissonPlatModel>> getRestoDrinks(String restoId) async {
    return await _userRepository.getRestoDrinks(restoId);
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
