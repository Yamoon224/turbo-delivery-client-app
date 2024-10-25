import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:shimmer/shimmer.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen>
    with SingleTickerProviderStateMixin {
  Set<int> selectedItems = {};
  bool isSelectionMode = false;
  List<Map<String, String>> favorites = [
    {
      'name': 'Pizza',
      'price': '8 500 F CFA',
      'restaurant': 'Agha',
      'image': 'assets/images/fav1.png'
    },
    {
      'name': 'Burger',
      'price': '8 500 F CFA',
      'restaurant': 'Agha',
      'image': 'assets/images/fav2.png'
    },
    {
      'name': 'Grande Pizza',
      'price': '8 500 F CFA',
      'restaurant': 'Agha',
      'image': 'assets/images/fav3.png'
    },
    {
      'name': 'Chawarma',
      'price': '8 500 F CFA',
      'restaurant': 'Burger',
      'image': 'assets/images/fav4.png'
    },
    {
      'name': 'Box de 10 croissant',
      'price': '8 500 F CFA',
      'restaurant': 'KFC',
      'image': 'assets/images/fav5.png'
    },
  ];

  bool isLoading = true;

  late AnimationController _animationController;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _animations = List.generate(
      favorites.length,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            (index / favorites.length) * 0.5,
            ((index + 1) / favorites.length) * 0.5,
            curve: Curves.easeOut,
          ),
        ),
      ),
    );

    // Simuler un chargement
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GradientText(
                  'Mes favoris',
                  style: AppTextStyles.title(),
                ),
                if (isSelectionMode)
                  PrimaryButton(
                    height: 30,
                    fontSize: "text7",
                    text: 'Annuler',
                    onPressed: () {
                      setState(() {
                        isSelectionMode = false;
                        selectedItems.clear();
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? _buildShimmerGrid()
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1,
                        crossAxisSpacing: 30,
                        mainAxisSpacing: 0,
                      ),
                      itemCount:
                          favorites.length, // Nombre d'éléments dans la grille
                      itemBuilder: (context, index) {
                        return _buildFavoriteItem(index);
                      },
                    ),
            ),
          ],
        ),
        if (isSelectionMode)
          Positioned(
            bottom: 20,
            right: 0,
            left: 0,
            child: Container(
              height: 50,
              width: 100,
              color: Colors.transparent,
              child: PrimaryButton(
                text: 'Effacer',
                onPressed: () {
                  setState(() {
                    favorites.removeWhere((item) =>
                        selectedItems.contains(favorites.indexOf(item)));
                    isSelectionMode = false;
                    selectedItems.clear();
                  });
                },
              ),
            ),
          )
      ],
    );
  }

  Widget _buildFavoriteItem(int index) {
    if (index >= favorites.length) return Container();

    final item = favorites[index];

    return AnimatedBuilder(
      animation: _animations[index],
      builder: (context, child) {
        return Transform.scale(
          scale: _animations[index].value,
          child: Opacity(
            opacity: _animations[index].value,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onLongPress: () {
          setState(() {
            if (!isSelectionMode) {
              isSelectionMode = true;
              selectedItems.add(index);
            }
          });
        },
        onTap: () {
          if (isSelectionMode) {
            setState(() {
              if (selectedItems.contains(index)) {
                selectedItems.remove(index);
              } else {
                selectedItems.add(index);
              }
              if (selectedItems.isEmpty) {
                isSelectionMode = false;
              }
            });
          }
        },
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          image: DecorationImage(
                            image: AssetImage(item['image']!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      if (isSelectionMode)
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: selectedItems.contains(index)
                                  ? AppColors.primaryRed
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['name']!,
                          style: AppTextStyles.body(fontWeight: "bold")),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Text(item['price']!,
                              style: AppTextStyles.body(
                                  size: "text7", color: AppColors.primaryRed)),
                          Container(
                            height: 2,
                            width: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: const BoxDecoration(
                              color: AppColors.lightGrey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text(item['restaurant']!,
                              style: AppTextStyles.body(
                                  size: "text7", color: AppColors.mediumGrey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isSelectionMode)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selectedItems.contains(index)
                        ? AppColors.primaryRed
                        : AppColors.white.withOpacity(0.5),
                    border: Border.all(color: AppColors.primaryRed),
                  ),
                  child: selectedItems.contains(index)
                      ? const Icon(
                          TablerIcons.check,
                          color: AppColors.white,
                          size: 16,
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1,
        crossAxisSpacing: 30,
        mainAxisSpacing: 10,
      ),
      itemCount: 6, // Nombre d'éléments de chargement à afficher
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[200]!,
          highlightColor: Colors.grey[100]!,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                height: 16,
                color: Colors.white,
              ),
              const SizedBox(height: 5),
              Container(
                width: 100,
                height: 12,
                color: Colors.white,
              ),
            ],
          ),
        );
      },
    );
  }
}
