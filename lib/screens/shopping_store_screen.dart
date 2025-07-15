import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:turbodeliveryclient/widgets/primary_button.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shimmer/shimmer.dart'; // Ajoutez cette importation

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/search_text_field.dart';

class ShoppingStoreScreen extends StatefulWidget {
  const ShoppingStoreScreen({super.key});

  @override
  State<ShoppingStoreScreen> createState() => _ShoppingStoreScreenState();
}

class _ShoppingStoreScreenState extends State<ShoppingStoreScreen>
    with TickerProviderStateMixin {
  final List<Map<String, String>> categories = [
    {"title": "Articles\nde mode", "image": "assets/images/shirt.png"},
    {"title": "Sports", "image": "assets/images/ball.png"},
    {"title": "Pour la\nmaison", "image": "assets/images/iron.png"},
    {
      "title": "Appareils\nélectroniques",
      "image": "assets/images/computer.png"
    },
  ];

  final List<Map<String, dynamic>> _allItems = [
    {
      "title": "Sandales en cuir couleur jaune",
      "vendor": "Agha",
      "price": "10000 FCFA",
      "imagePath": "assets/images/shoes.jpg",
    },
    {
      "title": "Robe d'été fleurie",
      "vendor": "DIA Fashion",
      "price": "28 600 FCFA",
      "imagePath": "assets/images/dress1.png",
    },
    {
      "title": "Robe de soirée; XL",
      "vendor": "DIA Fashion",
      "price": "34 000 FCFA",
      "imagePath": "assets/images/dress2.png",
    },
    {
      "title": "Sac à main rose doré",
      "vendor": "EBrand",
      "price": "14 000 FCFA",
      "imagePath": "assets/images/bag1.png",
    },
    {
      "title": "Sandales en cuir ",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
    },
    {
      "title": "Pull maron",
      "vendor": "DIA Fashion",
      "price": "8 600 FCFA",
      "imagePath": "assets/images/jacket1.png",
    },
    {
      "title": "Chaussures luxe femme dorées",
      "vendor": "DIA Fashion",
      "price": "28 600 FCFA",
      "imagePath": "assets/images/shoes1.png",
    },
  ];

  final List<Map<String, String>> brands = [
    {"name": "Oraimo", "image": "assets/images/oraimo.png"},
    {"name": "Bkoss", "image": "assets/images/bkoss.png"},
    {"name": "Patheo", "image": "assets/images/patheo.png"},
    {"name": "Babiken", "image": "assets/images/babiken.png"},
  ];

  final List<Map<String, dynamic>> _items = [
    {
      "title": "Nouvel arrivage ",
      "image": "assets/images/chaussure.png",
    },
    {
      "title": "Nouvel arrivage pour le soin du corps",
      "image": "assets/images/parfum.png",
    },
  ];

  bool _isLoading = true; // Ajoutez cette variable d'état

  late List<AnimationController> _animationControllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _loadData();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationControllers = List.generate(
      _allItems.length,
      (index) => AnimationController(
        duration: Duration(milliseconds: 300 + (index * 100)),
        vsync: this,
      ),
    );

    _animations = _animationControllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOut),
      );
    }).toList();
  }

  @override
  void dispose() {
    for (var controller in _animationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadData() async {
    // Simuler un chargement
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoading = false;
    });
    // Démarrer les animations après le chargement
    for (var controller in _animationControllers) {
      controller.forward();
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _items.shuffle();
      _allItems.shuffle();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Shopping & Magasins"),
        actions: [
          Center(
            child: PopupMenuButton<String>(
              offset: const Offset(0, 20),
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              onSelected: (String value) {
                if (value == 'Enregistrer dans la galerie') {
                  // _saveToGallery();
                } else if (value == 'Envoyer le reçu') {}
              },
              itemBuilder: (BuildContext context) {
                return <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'Ajouter un article',
                    child: Row(
                      children: [
                        const Icon(TablerIcons.package, size: 20),
                        const SizedBox(width: 10),
                        Text('Ajouter un article', style: AppTextStyles.body()),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'Créer un établissement',
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.createshopscreen);
                    },
                    child: Row(
                      children: [
                        const Icon(TablerIcons.building_store, size: 20),
                        const SizedBox(width: 10),
                        Text('Créer un établissement',
                            style: AppTextStyles.body()),
                      ],
                    ),
                  ),
                ];
              },
              child: Container(
                height: 26,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                margin: const EdgeInsets.only(right: 15),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: GradientText(
                    'Créer',
                    style: AppTextStyles.body(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppColors.primaryRed,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.itemsearchscreen);
                  },
                  child: AbsorbPointer(
                      child:
                          buildSearchField(hintText: "Chercher des articles", onChanged: (String value) {  })),
                ),
                const SizedBox(height: 10),
                _isLoading
                    ? _buildShimmerCategoriesList()
                    : _buildCategoriesList(),
                _isLoading
                    ? _buildShimmerTopShopsSection()
                    : _buildTopShopsSection(),
                const SizedBox(height: 10),
                _isLoading
                    ? _buildShimmerNewArrivalsGrid()
                    : _buildNewArrivalsGrid(),
                _isLoading ? _buildShimmerProductGrid() : _buildProductGrid(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesList() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 15),
            child: _buildCategoryItem(
              categories[index]["title"]!,
              categories[index]["image"]!,
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopShopsSection() {
    return Column(
      children: [
        Row(
          children: [
            GradientText(
              "Top des magasins",
              style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
            ),
            const Spacer(),
            _buildSeeAllButton(),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: brands.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 30),
                child: _buildBrandItem(
                    brands[index]["image"]!, brands[index]["name"]!),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNewArrivalsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _items.length,
      padding: const EdgeInsets.only(bottom: 10),
      itemBuilder: (context, index) => _buildNewArrivalItem(_items[index]),
    );
  }

  Widget _buildNewArrivalItem(Map<String, dynamic> item) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(
              image: AssetImage(item["image"]!),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          right: 8,
          left: 8,
          child: Container(
            height: 35,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.lightGrey),
              color: Colors.black.withOpacity(0.5),
            ),
            child: Center(
              child: Text(
                "Visiter",
                style: AppTextStyles.body(
                  color: AppColors.white,
                  fontWeight: "bold",
                ),
              ),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _allItems.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) => AnimatedBuilder(
        animation: _animations[index],
        builder: (context, child) {
          return Transform.scale(
            scale: _animations[index].value,
            child: _buildProductGridItem(_allItems[index]),
          );
        },
      ),
    );
  }

  Widget _buildProductGridItem(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () => _showProductDetails(context, item),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.lightGrey.withOpacity(0.4),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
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
              child: Image.asset(
                item["imagePath"],
                width: double.infinity,
                height: 95,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5.0), // Réduire le padding
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      item["title"],
                      style: AppTextStyles.body(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4), // Réduire l'espace vertical
                    _buildItemInfo(TablerIcons.building_store, item["vendor"]),
                    const SizedBox(height: 2), // Réduire l'espace vertical
                    _buildItemInfo(TablerIcons.coins, item["price"]),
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
                fontWeight: "bold",
                color: AppColors
                    .mediumGrey), // Utiliser une taille de texte plus petite
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildSeeAllButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: 30,
          width: 70,
          decoration: BoxDecoration(
            color: AppColors.lightGrey.withOpacity(0.4),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              "Voir tout",
              textAlign: TextAlign.center,
              style: AppTextStyles.body(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(String title, String imagePath) {
    return SizedBox(
      width: 60,
      child: Column(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(imagePath), fit: BoxFit.cover),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.lightGrey),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.body(),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandItem(String imagePath, String name) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.shopdetailscreen,
          arguments: {'name': name, 'image': imagePath}),
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          image:
              DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.lightGrey),
        ),
      ),
    );
  }

  void _showProductDetails(BuildContext context, Map<String, dynamic> item) {
    List<String> images = [
      item["imagePath"],
      "assets/images/bag.jpg",
      "assets/images/dress1.png",
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (BuildContext context) {
        int currentIndex = 0;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Stack(
              children: [
                Container(
                  height: MediaQuery.of(context).size.height * 0.84,
                  margin: const EdgeInsets.only(top: 30),
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CarouselSlider(
                        options: CarouselOptions(
                          aspectRatio: 1,
                          viewportFraction: 1,
                          enlargeCenterPage: true,
                          enableInfiniteScroll: false,
                          onPageChanged: (index, reason) {
                            setModalState(() {
                              currentIndex = index;
                            });
                          },
                        ),
                        items: images.map((image) {
                          return Builder(
                            builder: (BuildContext context) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  image,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: images.asMap().entries.map((entry) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 60.0,
                            height: 3.0,
                            margin: const EdgeInsets.symmetric(horizontal: 4.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(1.5),
                              color: currentIndex == entry.key
                                  ? AppColors.primaryRed
                                  : AppColors.lightGrey.withOpacity(0.4),
                            ),
                          );
                        }).toList(),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          // Ajout de SingleChildScrollView
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item["title"],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body(
                                        size: "text2", fontWeight: "bold"),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    "Robe noir taille M pour domestique",
                                    style: AppTextStyles.body(
                                        size: "text6",
                                        color: AppColors.mediumGrey),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              image: const DecorationImage(
                                                image: AssetImage(
                                                    "assets/images/bkoss.png"),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          GradientText(
                                            "Boutique",
                                            style: AppTextStyles.body(
                                                size: "text4",
                                                fontWeight: "bold"),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "Vêtements",
                                        style: AppTextStyles.body(
                                            color: AppColors.mediumGrey),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  GradientText(
                                    "2 500 FCFA",
                                    style: AppTextStyles.body(
                                      size: "text4",
                                      fontWeight: "bold",
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  RichText(
                                    text: TextSpan(
                                      text: "Matériel: ",
                                      style: AppTextStyles.body(
                                        color: AppColors.mediumGrey,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "100% Coton",
                                          style: AppTextStyles.body(
                                            fontWeight: "bold",
                                            color: AppColors.mediumGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  RichText(
                                    text: TextSpan(
                                      text: "Taille: ",
                                      style: AppTextStyles.body(
                                        color: AppColors.mediumGrey,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "M",
                                          style: AppTextStyles.body(
                                            fontWeight: "bold",
                                            color: AppColors.mediumGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: AppColors.lightGrey
                                                .withOpacity(0.3),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              ShaderMask(
                                                shaderCallback: (Rect bounds) {
                                                  return AppColors
                                                      .linearGradient
                                                      .createShader(bounds);
                                                },
                                                child: const Icon(
                                                    TablerIcons.heart,
                                                    color:
                                                        AppColors.primaryRed),
                                              ),
                                              const SizedBox(width: 5),
                                              GradientText("J’aime",
                                                  style: AppTextStyles.body()),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Container(
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: AppColors.lightGrey
                                                .withOpacity(0.3),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                TablerIcons.share,
                                              ),
                                              const SizedBox(width: 5),
                                              Text("Partager",
                                                  style: AppTextStyles.body()),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Container(
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: AppColors.lightGrey
                                                .withOpacity(0.3),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                  TablerIcons.brand_whatsapp,
                                                  color: Colors.green),
                                              const SizedBox(width: 5),
                                              Text("Whatsapp",
                                                  style: AppTextStyles.body(
                                                      color: Colors.green)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ]),
                          ),
                        ),
                      ),
                      PrimaryButton(
                        icon: TablerIcons.message_dots,
                        text: "Contacter le vendeur",
                        onPressed: () {
                          // Navigator.pop(context);
                          Navigator.pushNamed(context, AppRoutes.chatscreen,
                              arguments: {
                                'shopName': 'Boutique',
                                'shopImage': 'assets/images/bkoss.png',
                                'item': item,
                              });
                          // Action à effectuer lors du clic sur le bouton
                        },
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 3,
                  right: 10,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            spreadRadius: 1,
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(TablerIcons.x,
                          color: AppColors.black, size: 20),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Ajoutez ces nouvelles méthodes pour les effets de shimmer

  Widget _buildShimmerCategoriesList() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 15),
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                width: 60,
                child: Column(
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      height: 10,
                      width: 40,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmerTopShopsSection() {
    return Column(
      children: [
        Row(
          children: [
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 20,
                width: 120,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 30,
                width: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 30),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerNewArrivalsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 2,
      padding: const EdgeInsets.only(bottom: 10),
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
    );
  }

  Widget _buildShimmerProductGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 6,
      padding: EdgeInsets.zero,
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
    );
  }
}
