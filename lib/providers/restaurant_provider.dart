import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../models/restaurant_model.dart';
import '../repositories/user_repository.dart';
import '../services/api_service.dart';

class RestaurantProvider with ChangeNotifier {

  final apiService = ApiService(UserRepository(ApiClient()));
  List<RestaurantModel> _restaurants = [];

  List<RestaurantModel> get restaurants => _restaurants;

 /* void setRestaurants(List<RestaurantModel> restaurants) {
    _restaurants = restaurants;
    notifyListeners();
  }

  void addRestaurant(RestaurantModel restaurant) {
    _restaurants.add(restaurant);
    notifyListeners();
  }

  void removeRestaurant(String id) {
    _restaurants.removeWhere((restaurant) => restaurant.id == id);
    notifyListeners();
  }*/

  // Exemple de méthode pour charger les restaurants depuis une API
Future<void> getListOfRestaurants() async {
      try {
        print("**********getListOfRestaurants**************");

        // Appel de l'API pour récupérer la liste des restaurants
        final getListOfRestaurantsApi = await apiService.getListOfRestaurants();

        _restaurants = getListOfRestaurantsApi.map((restaurant) {
          if (restaurant is Map<String, dynamic>) {
            return RestaurantModel.fromJson(restaurant);
          } else {
            throw Exception("Invalid format: $restaurant");
          }
        }).toList();
        notifyListeners(); //
        //print("Restaurants successfully fetched: $restaurants");
      } catch (error) {
        //Navigator.pop(context);
        //Navigator.pushReplacementNamed(context, AppRoutes.signin);
        print("Error while fetching restaurants: $error");
        // Gérez les erreurs ici, par exemple en affichant un message utilisateur
      }
    }

}
