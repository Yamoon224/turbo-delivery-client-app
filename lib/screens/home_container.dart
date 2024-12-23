// lib/screens/home_screen.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:turbodeliveryclient/providers/user_provider.dart';
import 'package:turbodeliveryclient/widgets/primary_button.dart';
import '../api/api_client.dart';
import '../models/dish_model.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/search_text_field.dart';
import 'package:shimmer/shimmer.dart';

class HomeContainer extends StatefulWidget {
  static final GlobalKey<_HomeContainerState> globalKey = GlobalKey();

  final bool isLoading;
  const HomeContainer({super.key, required this.isLoading});

  @override
  State<HomeContainer> createState() => _HomeContainerState();
}

class _HomeContainerState extends State<HomeContainer>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _showPromotionBanner = true;
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  bool _isLoading = false;

  // Ajoutez ces variables
  List<OrderModel> _currentOrders = [];
  bool _isLoadingOrders = true;

  // Ajoutez cette liste au début de la classe _HomeContainerState
  final List<Map<String, String>> _partners = [
    {"name": "Agha", "logo": "assets/images/agha.png"},
    {"name": "DIA Fashion", "logo": "assets/images/diapic.png"},
    // {"name": "Carrefour", "logo": "assets/images/carrefour.png"},
    // {"name": "Burger King", "logo": "assets/images/burgerking.png"},
  ];

  // Combinez les listes d'articles alimentaires et non alimentaires
  final List<Map<String, dynamic>> _allItems = [
    // Articles alimentaires
    {
      "title": "Espeto de frango avec bacon",
      "vendor": "Agha",
      "duration": "45 min",
      "imagePath": "assets/images/food1.png",
      "type": "food"
    },
    {
      "title": "Frita d'Ignames",
      "vendor": "Agha",
      "duration": "45 min",
      "imagePath": "assets/images/food2.png",
      "type": "food"
    },
    {
      "title": "Poulet grillé aux herbes",
      "vendor": "Kayser",
      "duration": "30 min",
      "imagePath": "assets/images/food2.png",
      "type": "food"
    },
    {
      "title": "Salade César",
      "vendor": "Agha",
      "duration": "15 min",
      "imagePath": "assets/images/food1.png",
      "type": "food"
    },
    {
      "title": "Pizza Margherita",
      "vendor": "Agha",
      "duration": "20 min",
      "imagePath": "assets/images/food1.png",
      "type": "food"
    },
    {
      "title": "Sushi assortis",
      "vendor": "Agha",
      "duration": "25 min",
      "imagePath": "assets/images/food1.png",
      "type": "food"
    },
    // Articles non alimentaires
    {
      "title": "Sandales en cuir couleur jaune",
      "vendor": "Agha",
      "price": "10000 FCFA",
      "imagePath": "assets/images/food2.png",
      "type": "non_food"
    },
    {
      "title": "Robe d'été fleurie",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
      "type": "non_food"
    },
    {
      "title": "Robe d'été fleurie",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/bag.jpg",
      "type": "pub"
    },
    {
      "title": "Sac à main en cuir",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
      "type": "non_food"
    },
    {
      "title": "Sandales femmes",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
      "type": "non_food"
    },
    {
      "title": "Chemise en lin pour homme",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
      "type": "non_food"
    },
    {
      "title": "Offres spéciales chaussures",
      "vendor": "DIA Fashion",
      "duration": "Limitée",
      "imagePath": "assets/images/shoes.jpg",
      "type": "pub"
    },
  ];

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    loadCurrentOrders();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context);
    // switch (index) {
    //   case 1:
    //     Navigator.pushNamed(context, AppRoutes.profilscreen);
    //     break;
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.itemsearchscreen,
                      );
                    },
                    child: AbsorbPointer(
                      child: buildSearchField(
                        hintText: "Cherchez dans un magasin, trouvez un repas",
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  widget.isLoading
                      ? _buildCommandeEnCoursAvecShimmer()
                      : _buildCommandeAvecEffetMiroir(),
                  const SizedBox(height: 5),
                  _buildCategoryList(),
                  const SizedBox(height: 10),
                  _buildVendorList(),
                  const SizedBox(height: 10),
                  if (_showPromotionBanner) _buildPromotionBanner(),
                  const SizedBox(height: 10),
                  _buildProductGrid(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItemWithImage(
      String title, String imagePath, Function() onTap) {
    bool isShoppingCategory = title == "Shopping &\nmagasins";
    return InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            width: MediaQuery.of(context).size.width * 0.27,
            height: MediaQuery.of(context).size.width * 0.3,
            decoration: BoxDecoration(
              color: AppColors.lightGrey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Image.asset(imagePath,
                    width: 60, height: 60, fit: BoxFit.cover),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(size: "text7"),
                ),
              ],
            ),
          ),
          isShoppingCategory
              ? Positioned(
                  top: 5,
                  right: 5,
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return AppColors.linearGradient.createShader(bounds);
                    },
                    child: const Icon(TablerIcons.star_filled,
                        color: Colors.red, size: 15),
                  ),
                )
              : Container(),
        ],
      ),
    );
  }

  Widget _buildVendorItem(String name, String logoPath) {
    return Stack(
      clipBehavior: Clip.none, // Permet à l'étoile de déborder du Stack
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: AppColors.linearGradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Container(
            margin: const EdgeInsets.all(1),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Image.asset(
                  logoPath,
                  width: 21,
                  height: 21,
                  fit: BoxFit.cover,
                ),
                const SizedBox(width: 8),
                Text(name, style: AppTextStyles.body()),
              ],
            ),
          ),
        ),
        Positioned(
          top: -5,
          right: -5,
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              return AppColors.linearGradient.createShader(bounds);
            },
            child: const Icon(
              TablerIcons.star_filled,
              color: Colors.red,
              size: 15,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductGrid() {
    if (_isLoading) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: 6, // Nombre d'éléments shimmer
        itemBuilder: (context, index) => _buildShimmerGridItem(),
      );
    }

    return FutureBuilder<List<DishModel>>(
      future: _apiService.getAllFood(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerGrid();
        }

        if (snapshot.hasError) {
          return Column(
            children: [
              Text(
                "Une erreur s'est produite lors du chargement des plats",
                style: AppTextStyles.body(color: AppColors.lightRed),
              ),
              PrimaryButton(
                onPressed: () {
                  _apiService.getAllFood();
                },
                text: "Réessayer",
              ),
            ],
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              "Aucun plat disponible",
              style: AppTextStyles.body(color: AppColors.mediumGrey),
            ),
          );
        }

        final dishes = snapshot.data!;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.85,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: dishes.length,
          itemBuilder: (context, index) => _buildProductGridItem(dishes[index]),
        );
      },
    );
  }

  Widget _buildProductGridItem(DishModel dish) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.fooddetailscreen,
          arguments: dish,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.4),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              child: Image.network(
                getFilePathResto(dish.imageUrl),
                width: double.infinity,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 120,
                    color: Colors.grey[300],
                    child: const Icon(Icons.error),
                  );
                },
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      dish.libelle,
                      style: AppTextStyles.body(size: "text7"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _buildItemInfo(TablerIcons.building_store,
                        dish.restaurant.nomEtablissement),
                    const SizedBox(height: 2),
                    _buildItemInfo(TablerIcons.clock, "${dish.cookTime} min"),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon,
            size: 14,
            color: AppColors.mediumGrey), // Réduire la taille de l'icône
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.body(
                size: "text8",
                color: AppColors
                    .mediumGrey), // Utiliser une taille de texte plus petite
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildOfferItemWithImage(String title, String imagePath) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.blue[900],
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.local_offer, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Image.asset(imagePath, width: 100, height: 100),
        ],
      ),
    );
  }

  Widget _buildPromotionBanner() {
    return Stack(
      children: [
        Container(
          height: 130,
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: AssetImage('assets/images/pub1.png'),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        Positioned(
          bottom: -3,
          left: 10,
          child: TextButton(
            onPressed: () {
              // Ajouter la logique pour ouvrir la section shopping
            },
            child: Text('Ouvrir',
                style: AppTextStyles.body(
                    size: "text4", fontWeight: "bold", color: AppColors.white)),
          ),
        ),
        Positioned(
          top: 5,
          right: 5,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _showPromotionBanner = false;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.7),
                shape: BoxShape.circle,
              ),
              child: const Icon(TablerIcons.x, size: 20, color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String title,
      {bool isLogout = false, bool isContact = false}) {
    bool isSelected = _selectedIndex == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: isSelected && !isLogout && !isContact
          ? const BoxDecoration(
              gradient: AppColors.linearGradient,
            )
          : null,
      child: ListTile(
        minTileHeight: 50,
        leading: isLogout
            ? ShaderMask(
                shaderCallback: (Rect bounds) {
                  return AppColors.linearGradient.createShader(bounds);
                },
                child: Icon(icon, color: Colors.white),
              )
            : Icon(icon, color: isSelected ? Colors.white : Colors.black),
        title: isLogout
            ? ShaderMask(
                shaderCallback: (Rect bounds) {
                  return AppColors.linearGradient.createShader(bounds);
                },
                child: Text(
                  title,
                  style: AppTextStyles.body(color: Colors.white),
                ),
              )
            : Text(
                title,
                style: AppTextStyles.body(
                    color: isSelected ? Colors.white : Colors.black),
              ),
        onTap: () {
          if (isLogout) {
            // Ajoutez ici la logique de déconnexion
            Navigator.of(context).pop();
          } else if (isContact) {
            // Ajoutez ici la logique pour "Nous contacter"
            Navigator.of(context).pop();
            // Vous pouvez ajouter d'autres actions ici, comme ouvrir une page de contact
          } else {
            _onItemTapped(index);
          }
        },
      ),
    );
  }

  Widget _buildCategoryList() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildCategoryItemWithImage(
            "Commander à\nmanger", "assets/images/burger.png", () {
          Navigator.pushNamed(context, AppRoutes.orderfoodscreen);
        }),
        _buildCategoryItemWithImage(
            "Demander un\ncoursier", "assets/images/box.png", () {
          Navigator.pushNamed(context, AppRoutes.courieraskingscreen);
        }),
        //"assets/images/robe.png"
        _buildCategoryItemWithImage(
            "Shopping &\nmagasins", "assets/images/dressblur.png", () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(TablerIcons.info_circle, color: AppColors.white),
                  const SizedBox(width: 20),
                  Text(
                    "Ce service sera disponible prochainement !",
                    style: AppTextStyles.body(
                      color: AppColors.white,
                      fontWeight: "medium",
                    ),
                  ),
                ],
              ),
              elevation: 2,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              margin: const EdgeInsets.all(20),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildVendorList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _partners.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _buildVendorItem(
                    _partners[index]["name"]!, _partners[index]["logo"]!),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPubItem(Map<String, dynamic> item) {
    return Container(
      decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.4),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 0),
            ),
          ]),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              item["imagePath"],
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item["title"],
                    style: AppTextStyles.body(
                      size: "text6",
                      color: AppColors.white,
                      fontWeight: "bold",
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Des offres incroyables vous attendent dès aujourd'hui",
                    style: AppTextStyles.body(
                      size: "text7",
                      color: AppColors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerEffect() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Shimmer pour la barre de recherche
                  Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Shimmer pour les catégories
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      3,
                      (index) => Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.27,
                          height: MediaQuery.of(context).size.width * 0.3,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Shimmer pour la liste des vendeurs
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              width: 100,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Shimmer pour la bannière promotionnelle
                  Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 130,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Shimmer pour la grille de produits
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: 6,
                    itemBuilder: (context, index) => Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerGridItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 120,
              color: Colors.white,
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 12,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 10,
                    width: 100,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => _buildShimmerGridItem(),
    );
  }

  Widget _buildCommandeEnCoursAvecShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        // height: 63,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white, // Placeholder couleur
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Container(
                height: 16,
                color: Colors.white, // Placeholder pour le texte
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 35,
              width: 80,
              color: Colors.white, // Placeholder pour le bouton
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandeAvecEffetMiroir() {
    if (_currentOrders.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        if (_currentOrders.length == 1) {
          Navigator.pushNamed(context, AppRoutes.orderdonescreen, arguments: {
            'orderId': _currentOrders.first.id,
          });
        } else {
          _showOrdersBottomSheet();
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!.withOpacity(0.5),
              highlightColor: Colors.grey[100]!.withOpacity(0.5),
              child: Container(
                width: 120,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/burger.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    _currentOrders.length == 1
                        ? "Commande #${_currentOrders.first.id}"
                        : "Vous avez ${_currentOrders.length} commandes",
                    style: AppTextStyles.body(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: PrimaryButton(
                    height: 35,
                    onPressed: () {
                      if (_currentOrders.length == 1) {
                        Navigator.pushNamed(context, AppRoutes.orderdonescreen,
                            arguments: {
                              'orderId': _currentOrders.first.id,
                            });
                      } else {
                        _showOrdersBottomSheet();
                      }
                    },
                    text: _currentOrders.length == 1 ? "Détails" : "Afficher",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> loadCurrentOrders() async {
    if (!mounted) return;

    setState(() => _isLoadingOrders = true);
    try {
      final orders = await _apiService.getOrder();
      if (!mounted) return;

      setState(() {
        _currentOrders = orders;
        _isLoadingOrders = false;
      });
    } catch (e) {
      debugPrint('Erreur lors du chargement des commandes: $e');
      if (!mounted) return;

      setState(() {
        _isLoadingOrders = false;
      });
    }
  }

  void _showOrdersBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Vos commandes en cours",
              style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _currentOrders.length,
                itemBuilder: (context, index) {
                  final order = _currentOrders[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: const DecorationImage(
                          image: AssetImage('assets/images/burger.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    title: Text("Commande #${order.id}",
                        style: AppTextStyles.body(fontWeight: "bold")),
                    subtitle: Text(order.orderState.toString(),
                        style: AppTextStyles.body()),
                    trailing: GradientText(
                        "${order.totalAmount.toString()} F CFA",
                        style: AppTextStyles.body(
                            fontWeight: "bold", size: "text5")),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(
                        context,
                        AppRoutes.orderdonescreen,
                        arguments: {
                          'orderId': order.id,
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
