class FavoriteItem {
  final String statutUpdate;
  final String favoryMId;
  final String restaurantId;
  final String logoUrl;
  final String name;
  final String openingHours;
  final String commune;

  FavoriteItem({
    required this.statutUpdate,
    required this.favoryMId,
    required this.restaurantId,
    required this.logoUrl,
    required this.name,
    required this.openingHours,
    required this.commune,
  });

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      statutUpdate: json['statutUpdate'] ?? '',
      favoryMId: json['favoryMId'] ?? '',
      restaurantId: json['restaurantId'] ?? '',
      logoUrl: json['logo_url'] ?? '',
      name: json['name'] ?? '',
      openingHours: json['openingHours'] ?? '',
      commune: json['commune'] ?? '',
    );
  }
}