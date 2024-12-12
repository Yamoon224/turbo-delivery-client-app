import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../repositories/user_repository.dart';
import '../services/api_service.dart';

class FavoriteProvider extends ChangeNotifier {
  final apiService = ApiService(UserRepository(ApiClient()));

  Future<void> loadFavorites(BuildContext context) async {
    try {
      final favoritesList = await apiService.getListUserFavapi();
      _favoriteRestaurantIds.addAll(favoritesList.map((fav) => fav.id));
      notifyListeners();
    } catch (error) {
      //print(error);
    }
  }

  final Set<String> _favoriteRestaurantIds = {};
  Set<String> get favoriteRestaurantIds => _favoriteRestaurantIds;

  void toggleFavorite(String restaurantId) {
    if (_favoriteRestaurantIds.contains(restaurantId)) {
      _favoriteRestaurantIds.remove(restaurantId);
      apiService.addFav(restaurantId);
    } else {
      _favoriteRestaurantIds.add(restaurantId);
      apiService.addFav(restaurantId);
    }
    notifyListeners();
  }

  bool isFavorite(String restaurantId) {
    return _favoriteRestaurantIds.contains(restaurantId);
  }

  static FavoriteProvider of(BuildContext contxt, {bool listen = true}) {
    return Provider.of<FavoriteProvider>(
      contxt,
      listen: listen,
    );
  }
}
