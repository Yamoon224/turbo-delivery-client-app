import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/dish_model.dart';
import '../models/restaurant_model.dart';
import '../services/api_service.dart';
import '../api/api_client.dart';
import '../repositories/user_repository.dart';

class CartProvider with ChangeNotifier {
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  Map<String, CartItemModel> _items = {};
  String? _currentRestaurantId;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> loadCartFromServer() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.getCart();
    } catch (e) {
      print('Erreur lors du chargement du panier: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  CartProvider([Map<String, dynamic>? initialData]) {
    if (initialData != null) {
      updateCartFromJson(initialData);
    }
  }

  Map<String, CartItemModel> get items => {..._items};

  int get itemCount {
    int count = _items.length;
    return count;
  }

  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, item) {
      total += (item.productPrice ?? 0) * (item.quantity ?? 0);
    });
    return total;
  }

  void updateCartFromJson(Map<String, dynamic> json) {
    try {
      List<dynamic>? platsList = json['Plats'] as List?;
      if (platsList == null) {
        platsList = [];
        print('Erreur: Plats est null dans le JSON');
        return;
      }

      final dishes = platsList.map((p) => DishModel.fromJson(p)).toList();
      final dishesMap = {for (var dish in dishes) dish.id: dish};

      final userCart = json['UserCart'] as Map<String, dynamic>?;
      final cartItems = userCart?['cartItemMs'] as List?;

      if (cartItems == null) {
        print('Erreur: cartItemMs est null dans le JSON');
        return;
      }

      _items.clear();
      for (var item in cartItems) {
        final id = item['id'];
        final productId = item['productId'];

        if (id != null) {
          final cartItem = CartItemModel.fromJson(item);
          if (productId != null && dishesMap.containsKey(productId)) {
            cartItem.attachDish(dishesMap[productId]!);
          } else {
            print('Impossible d\'attacher le plat pour productId: $productId');
          }
          _items[id] = cartItem;
        }
      }

      notifyListeners();
    } catch (e) {
      print('Erreur lors de la mise à jour du panier: $e');
    }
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

  void addItem(CartItemModel cartItem) {
    if (cartItem.productId == null || cartItem.quantity == null) {
      print('Erreur : productId ou quantity est null');
      return;
    }

    CartItemModel? existingCartItem;
    _items.forEach((key, item) {
      if (item.productId == cartItem.productId) {
        existingCartItem = item;
      }
    });

    if (existingCartItem != null) {
      _items.update(
        existingCartItem!.id!,
        (existing) => CartItemModel(
          id: existing.id,
          status: existing.status,
          deleted: existing.deleted,
          dateCreation: existing.dateCreation,
          dateEdition: DateTime.now(),
          productId: existing.productId,
          quantity: (existing.quantity ?? 0) + 1,
          productPrice: existing.productPrice,
          totalAmount:
              (existing.productPrice ?? 0) * ((existing.quantity ?? 0) + 1),
          itemType: existing.itemType,
          dish: existing.dish ?? cartItem.dish,
          drinkId: existing.drinkId ?? cartItem.drinkId,
        ),
      );
    } else {
      if (cartItem.id != null) {
        _items[cartItem.id!] = cartItem;
      }
    }

    notifyListeners();
  }

  addDrink(CartItemModel cartItem) {
    _items[cartItem.id!] = cartItem;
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

    if (_items[id]!.quantity! > 1) {
      _items.update(
        id,
        (existingItem) => CartItemModel(
          id: existingItem.id,
          status: existingItem.status,
          deleted: existingItem.deleted,
          dateCreation: existingItem.dateCreation,
          dateEdition: DateTime.now(),
          productId: existingItem.productId,
          quantity: existingItem.quantity! - 1,
          productPrice: existingItem.productPrice,
          totalAmount: existingItem.totalAmount! - existingItem.productPrice!,
          itemType: existingItem.itemType,
          dish: existingItem.dish,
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

  CartItemModel? getItemById(String productId) {
    try {
      return _items.values.firstWhere((item) => item.productId == productId);
    } catch (e) {
      return null;
    }
  }

  bool isInCart(String productId) {
    return _items.values.any((item) => item.productId == productId);
  }

  void updateItemQuantity(String id, int quantity) {
    if (!_items.containsKey(id)) return;

    if (quantity <= 0) {
      removeItem(id);
    } else {
      _items.update(
        id,
        (existingItem) => CartItemModel(
          id: existingItem.id,
          status: existingItem.status,
          deleted: existingItem.deleted,
          dateCreation: existingItem.dateCreation,
          dateEdition: DateTime.now(),
          productId: existingItem.productId,
          quantity: quantity,
          productPrice: existingItem.productPrice,
          totalAmount: existingItem.totalAmount,
          itemType: existingItem.itemType,
        ),
      );
    }
    notifyListeners();
  }

  void loadFromJson(Map<String, dynamic> json) {
    final userCart = json['UserCart'];
    final dishes =
        (json['Plats'] as List).map((p) => DishModel.fromJson(p)).toList();

    final dishesMap = {for (var dish in dishes) dish.id: dish};

    final cartItems = (userCart['cartItemMs'] as List).map((item) {
      final cartItem = CartItemModel.fromJson(item);
      if (dishesMap.containsKey(cartItem.productId)) {
        cartItem.attachDish(dishesMap[cartItem.productId]!);
      }
      return cartItem;
    }).toList();

    _items = {for (var item in cartItems) item.id!: item};
    notifyListeners();
  }

  List<CartItemModel> get itemsWithDetails =>
      _items.values.where((item) => item.dish != null).toList();

  RestaurantModel? get currentRestaurant {
    if (_items.isEmpty) return null;
    return _items.values.first.dish?.restaurant;
  }

  int getQuantityForProduct(String productId) {
    return items.values
        .firstWhere(
          (item) => item.productId == productId,
          orElse: () => CartItemModel(
            id: '',
            productId: productId,
            quantity: 0,
            itemType: 'FOOD',
            status: 1,
            deleted: false,
            dateCreation: DateTime.now(),
            dateEdition: DateTime.now(),
            productPrice: 0,
            totalAmount: 0,
          ),
        )
        .quantity!;
  }

  void clearCart() {
    _items.clear();
    _currentRestaurantId = null;
    notifyListeners();
  }
}
