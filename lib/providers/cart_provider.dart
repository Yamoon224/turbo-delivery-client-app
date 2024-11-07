import 'package:flutter/foundation.dart';
import '../models/item.dart';

class CartProvider with ChangeNotifier {
  Map<String, Item> _items = {};
  String? _currentRestaurantId;

  CartProvider() {
    // Ajouter un élément par défaut
    addItem(Item(
      id: '1',
      name: 'Double Burger au fromage',
      image: 'assets/images/food4.png',
      price: 8500,
      duration: "40 min",
      quantity: 1,
      restaurantId: 'agha',
    ));
  }

  Map<String, Item> get items => {..._items};

  int get itemCount => _items.length;

  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, item) {
      total += item.price * item.quantity;
    });
    return total;
  }

  // Vérifier si on peut ajouter un article d'un nouveau restaurant
  bool canAddItem(String restaurantId) {
    print('currentRestaurantId: $_currentRestaurantId');
    if (_items.isEmpty) {
      _currentRestaurantId = restaurantId;
      return true;
    }
    return _currentRestaurantId == restaurantId;
  }

  void addItem(Item item) {
    print('restaurantId1: ${item.restaurantId}');
    if (!canAddItem(item.restaurantId)) {
      throw Exception(
          'Impossible d\'ajouter des articles de différents restaurants');
    }

    if (_items.containsKey(item.id)) {
      _items.update(
        item.id,
        (existingItem) => Item(
          id: existingItem.id,
          name: existingItem.name,
          image: existingItem.image,
          price: existingItem.price,
          duration: existingItem.duration,
          quantity: existingItem.quantity + 1,
          restaurantId: existingItem.restaurantId,
        ),
      );
    } else {
      _items.putIfAbsent(item.id, () => item);
    }
    notifyListeners();
  }

  void removeItem(String id) {
    _items.remove(id);
    if (_items.isEmpty) {
      _currentRestaurantId = null;
    }
    notifyListeners();
  }

  void decrementQuantity(String id) {
    if (!_items.containsKey(id)) return;

    if (_items[id]!.quantity > 1) {
      _items.update(
        id,
        (existingItem) => Item(
          id: existingItem.id,
          name: existingItem.name,
          image: existingItem.image,
          price: existingItem.price,
          duration: existingItem.duration,
          quantity: existingItem.quantity - 1,
          restaurantId: existingItem.restaurantId,
        ),
      );
    } else {
      _items.remove(id);
      if (_items.isEmpty) {
        _currentRestaurantId = null;
      }
    }
    notifyListeners();
  }

  void clear() {
    _items = {};
    _currentRestaurantId = null;
    notifyListeners();
  }

  // Ajouter cette méthode pour vérifier si un article est dans le panier
  Item? getItemByName(String name) {
    try {
      return _items.values.firstWhere((item) => item.name == name);
    } catch (e) {
      return null;
    }
  }

  // Ajouter cette méthode pour mettre à jour la quantité
  void updateItemQuantity(String id, int quantity) {
    if (!_items.containsKey(id)) return;

    if (quantity <= 0) {
      removeItem(id);
    } else {
      _items.update(
        id,
        (existingItem) => Item(
          id: existingItem.id,
          name: existingItem.name,
          image: existingItem.image,
          price: existingItem.price,
          duration: existingItem.duration,
          quantity: quantity,
          restaurantId: existingItem.restaurantId,
        ),
      );
    }
    notifyListeners();
  }
}
