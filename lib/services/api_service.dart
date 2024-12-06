import 'package:flutter/cupertino.dart';

import '../api/api_client.dart';
import '../models/cart_item_model.dart';
import '../models/dish_model.dart';
import '../models/plat.dart';
import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import '../repositories/user_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'storage_service.dart';

class ApiService {
  final UserRepository _userRepository;

  final _storageService = StorageService();


  ApiService(this._userRepository,);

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
    await _storageService.saveToken(response['auhToken']);
    print(response);
    return response;
  }

  Future<dynamic> setPassword(String password, String phoneNumber) async {
    try {
      final response = await _userRepository.setPassword(password, phoneNumber);

      // Sauvegarde des tokens
      await _storageService.saveToken(response['auhToken']);

      return response;
    } catch (e) {
      print('Erreur lors de la définition du mot de passe : $e');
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

  Future<dynamic> resetPasswordStepFinal(String password, String phoneNumber) async {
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

//C.FAV RESTAURANTS
  Future<List> getFoodType() async {
    return await _userRepository.getfoodType();
  }

  /*Future<List> filterFood() async {
    return await _userRepository.filterFood();
  }*/
  Future<List<Plat>> filterFood(Map<String, dynamic> filterData) async {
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
  Future<List> allPrice() async {
    return await _userRepository.allPrice();
  }

  Future<List> getListOfRestaurants() async {
    return await _userRepository.getListOfRestaurants();
  }

  Future<List> searchRestaurant() async {
    return await _userRepository.getListOfRestaurants();
  }
/*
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
*/
  Future<Map<String, dynamic>> getCart() async {
    return await _userRepository.getCart();
  }
  //C.FAV SERVICE
  Future<List<dynamic>> getListUserFavapi() async {
    try {
      final response = await _userRepository.getListUserFavrepo();
      return response;
    } catch (error) {
      print("Erreur lors du get liste de user fav : $error");
      return [];
    }
  }

  Future<List<dynamic>>  updateRestoFav(String myfavrestoId, bool satutAddDel) async {
     await _userRepository
        .updateRestoFav(myfavrestoId,satutAddDel);
     return [];
  }
  Future<List<dynamic>>  deleteRestoreUserFav(String myfavrestoId) async {
    await _userRepository
        .deleteRestoreUserFav(myfavrestoId);
    return [];
  }


  Future<List<dynamic>> addFav(String myfavrestoId) async {
    try {
      await _userRepository.addFav(myfavrestoId);
      print("userrepoadding");

      return [myfavrestoId];

    } catch (error) {
      print("Error adding favorite: $myfavrestoId, ${[myfavrestoId]}  et  $error");

      return [];
    }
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
