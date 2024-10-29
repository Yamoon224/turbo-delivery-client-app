class Item {
  final String id;
  final String name;
  final String image;
  final double price;
  int quantity;
  final String duration;
  final String restaurantId; // Pour gérer les articles par restaurant

  Item({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    this.quantity = 1,
    required this.restaurantId,
    required this.duration,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'price': price,
      'quantity': quantity,
      // 'restaurantId': restaurantId,
      'duration': duration,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'],
      name: map['name'],
      image: map['image'],
      price: map['price'],
      quantity: map['quantity'],
      restaurantId: map['restaurantId'],
      duration: map['duration'],
    );
  }
}
