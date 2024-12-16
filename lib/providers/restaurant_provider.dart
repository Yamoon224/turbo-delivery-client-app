import 'package:flutter/material.dart';
import '../models/restaurant_model.dart';

class RestaurantProvider with ChangeNotifier {
  List<RestaurantModel> _restaurants = [];

  List<RestaurantModel> get restaurants => _restaurants;

  void updateRestaurants(List<RestaurantModel> restaurants) {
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
  }

  // Exemple de méthode pour charger les restaurants depuis une API
  Future<void> fetchRestaurants() async {
    try {
      // Appel API ici
      await Future.delayed(const Duration(seconds: 2)); // Simulé
      // final response = await apiService.getRestaurants();

      notifyListeners();
    } catch (e) {
      print(e);
      notifyListeners();
    }
  }
}
