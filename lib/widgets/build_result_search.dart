import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../providers/favorite_provider.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import 'gradient_text.dart';

class ResultSearch extends StatelessWidget {
  final String restaurantName;
  final String restoId;
  final String? image;

  final String? logo;
  final String? cookTime;
  final int? price;
  final bool isDish;
  final String foodName;
  final dynamic arguments;

  const ResultSearch({
    Key? key,
    required this.restaurantName,
    required this.restoId,
    required this.image,
    required this.logo,
    required this.cookTime,
    required this.price,
    required this.isDish,
    required this.foodName,
    required this.arguments,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favoriteState = Provider.of<FavoriteProvider>(context);
    return GestureDetector(
      onTap: () {
        if (isDish) {
          Navigator.pushNamed(
            context,
            AppRoutes.fooddetailscreen,
            arguments: arguments,
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    image ?? "assets/icons/icon768.png",
                    width: double.infinity,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    height: 40,
                    width: 40,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: NetworkImage(logo ?? "assets/icons/icon768.png"),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                if (!isDish)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: () {
                        favoriteState.toggleFavorite(restoId);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.black.withOpacity(0.5),
                        ),
                        child: Icon(
                          favoriteState.isFavorite(restoId)
                              ? TablerIcons.heart_filled
                              : TablerIcons.heart,
                          color: favoriteState.isFavorite(restoId)
                              ? AppColors.primaryRed
                              : AppColors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurantName,
                  style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
                ),
                if (isDish)
                  Row(
                    children: [
                      Text(
                        foodName,
                        style: AppTextStyles.body(size: "text5"),
                      ),
                      const SizedBox(width: 5),
                      const Icon(TablerIcons.clock,
                          size: 15, color: Colors.grey),
                      Text(
                        ' $cookTime',
                        style: AppTextStyles.body(color: Colors.grey),
                      ),
                      const SizedBox(width: 10),
                      GradientText(
                        ' $price F CFA',
                        style: AppTextStyles.body(
                          color: AppColors.primaryRed,
                          fontWeight: 'bold',
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
