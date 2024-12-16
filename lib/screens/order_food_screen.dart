import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:turbodeliveryclient/api/api_client.dart';
import 'package:turbodeliveryclient/providers/user_provider.dart';
import 'package:turbodeliveryclient/repositories/user_repository.dart';
import 'package:turbodeliveryclient/services/api_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/search_text_field.dart';
import '../providers/favorite_provider.dart'; // Adjust the path if necessary

class OrderFoodScreen extends StatefulWidget {
  const OrderFoodScreen({super.key,});

  @override
  State<OrderFoodScreen> createState() => _OrderFoodScreenState();
}

class _OrderFoodScreenState extends State<OrderFoodScreen>
    with TickerProviderStateMixin {
  int currentIndex = 0;
  // Ajoutez ces nouvelles variables
  late AnimationController _controller;
  late Animation<double> _sizeAnimation;
  late Animation<Color?> _colorAnimation;
  late List<AnimationController> _foodTypeAnimationControllers;
  late List<Animation<double>> _foodTypeAnimations;
  late AnimationController _foodTypeAnimationController;
  late AnimationController _restaurantAnimationController;
  late List<Animation<double>> _restaurantScaleAnimations;
  late List<Animation<double>> _restaurantOpacityAnimations;
  Map<String, AnimationController> _controllers = {};
  Map<String, Animation<double>> _scaleAnimations = {};


  List<Map<String, String>> favoriteRestos = []; // Liste des IDs des favoris
  bool isLoading = true; // Indicateur de chargement
  //Map<String, bool> favorites = {};
  List<Map<String, String>> favorites = [
    /*{
      'name': 'Box de 10 croissant',
      'price': '8 500 F CFA',
      'restaurant': 'KFC',
      'image': 'assets/images/fav5.png'
    },*/
  ];
  Map<String, bool> favoritelistz = {};
  bool _isLoading = true;

  final apiService = ApiService(UserRepository(ApiClient()));
  String? userName;
  String? userGender;
  String? userCurrentLoctaion;
  // Access favoriteRestaurantIds from Provider
  /// Inside your order.dart widget

  //X.PUB
  List<String> imagesPub = [
    //'assets/images/festinfamilliale.png',
    /*'assets/images/festinfamilliale.png',
    'assets/images/festinfamilliale.png',
    'assets/images/festinfamilliale.png',*/
  ];

  //C.User
  // FONCTION
  Future<void> fetchUserName() async {
    print(Provider.of<UserProvider>(context, listen: false).user!.nom);
    final name = Provider.of<UserProvider>(context, listen: false).user!.nom;
    final gender =
        Provider.of<UserProvider>(context, listen: false).user!.gender;
    setState(() {
      userName = name ?? "Utilisateur inconnu";
      userGender = gender ?? "HOMME";
    });
  }

  Future<void> fetchPosition() async {
    try {
      // Vérifier les permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            userCurrentLoctaion = "Accès à la localisation refusé";
          });
          return;
        }
      }

      // Obtenir la position actuelle
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Convertir les coordonnées en adresse
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          userCurrentLoctaion =
              "${place.locality ?? ''}, ${place.subLocality ?? ''}".trim();
        });
      } else {
        setState(() {
          userCurrentLoctaion = "Localisation non trouvée";
        });
      }
    } catch (error) {
      print("Erreur lors de la récupération de la position: $error");
      setState(() {
        userCurrentLoctaion = "Erreur de localisation";
      });
    }
  }

  //C.RESTAURANTS

  // LISTES
  List<Map<String, dynamic>> filterResto = [];

  //List<Map<String, String>> foodTypes  = [];
  final List<Map<String, String>> foodTypes = [
    {"name": 'Burger', "image": 'assets/images/burger.png'},
    {"name": 'Desserts', "image": 'assets/images/dessert.png'},
    {"name": 'Poulet', "image": 'assets/images/poulet.png'},
    {"name": 'Boissons', "image": 'assets/images/boisson.png'},
    {"name": 'Pizza', "image": 'assets/images/pizza.png'},
    {"name": 'Crêpes', "image": 'assets/images/crepe.png'},
    {"name": 'Patisserie', "image": 'assets/images/patisserie.png'},
    {"name": 'Maraiche', "image": 'assets/images/maraiche.png'},
  ];

  List<Map<String, dynamic>> restaurants = [];
  /* List<Map<String, dynamic>> restaurants = [
    {
      "name": "Agha",
      "image": "assets/images/res1.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Petit Café",
      "image": "assets/images/res2.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Eric Kayser",
      "image": "assets/images/res3.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Hamburger",
      "image": "assets/images/res4.png",
      "duration": "35 min",
      "rating": 4.8,
    },
  ];
*/

  //  FONCTION
  Future<void> getFoodType() async {
    print("**********getFoodType**************");
    final foodTypeApi = await apiService.getFoodType();
    print(foodTypeApi);
  }

  Future<void> getListOfRestaurants() async {
    try {
      print("**********getListOfRestaurants**************");

      // Appel de l'API pour récupérer la liste des restaurants
      final getListOfRestaurantsApi = await apiService.getListOfRestaurants();

      setState(() {
        restaurants = getListOfRestaurantsApi.map((restaurant) {
          if (restaurant is Map<String, dynamic>) {
            return {
              "restoId" : restaurant['id'] ?? "id not found",
              "name": restaurant["nomEtablissement"] ?? "unknowfunc",
              "logo": restaurant["logo"] ?? "assets/icons/icon768.png",

              "image": restaurant["logo"] ?? "assets/icons/icon768.png",
              "commune": restaurant["commune"] ?? "Unknown Commune",
              //"duration": restaurant["duration"] ?? "unknowfunnc",
              //"rating": restaurant["rating"] ?? 0.0,
            };
          } else {
            throw Exception("Invalid format: $restaurant");
          }
        }).toList();
      });
      //print("Restaurants successfully fetched: $restaurants");
    } catch (error) {
      //Navigator.pop(context);
      //Navigator.pushReplacementNamed(context, AppRoutes.signin);
      print("Error while fetching restaurants: $error");
      // Gérez les erreurs ici, par exemple en affichant un message utilisateur
    }
  }
/*
  Future<void> _loadFavorites() async {
    try {
      print("Chargement des favoris depuis l'API...");
      final favoritesListO = await apiService.getListUserFavapi();
      print("favoritesListO: $favoritesListO");
      setState(() {
        favoriteRestos = [
          for (var fav in favoritesListO)
            {
              'statutUpdate': fav['favoryM']['delete'],
              //'restaurantId': fav['favoryM']['restaurantId'] as String? ?? '', // Store restaurantId
              'restaurantId': fav['restaurantResponse']['id'] ?? '' ,
            }
        ] ;
        print("Favoris chargés : $favoriteRestos");
      });
    } catch (error) {
      print("Error loading favorites: $error");
    }
  }
*/

  Future<void> _loadFavorites() async {
    try {
      print("Chargement des favoris depuis l'API...");
      final favoritesList = await apiService.getListUserFavapi();
      setState(() {
        favorites = [
          for (var fav in favoritesList)
            {
              'statutUpdate': fav['favoryM']['delete'] == true ? 'true' : 'false',
              'restaurantId': fav['favoryM']['restaurantId'] as String, // Stockez l'ID du restaurant ici
              // ... autres propriétés ...
            }
        ];
         print('favoriteRestos mis à jour: $favoriteRestos'); //...
      });
    } catch (error) {
      // ...
    }
  }

  @override
  void initState() {
    super.initState();

    getFoodType();
    getListOfRestaurants();
    fetchUserName();
    fetchPosition();
    Provider.of<FavoriteState>(context, listen: false).loadFavorites(context);
    //_loadFavorites();
    //_loadFavorites();
    //_loadFavoritesFromSharedPrefs();

    _loadFavorites().then((_) {
      // Initialiser les favoris après le chargement des données
      print('Début de la boucle for');
      setState((){
      for (var restaurant in restaurants) {
        String name = restaurant["nomEtablissement"];
        String restoId = restaurant["restoId"];

        // Vérifier si le restaurant est dans les favoris
        bool isFavorite = favoriteRestos.any((fav) =>
        fav['restaurantId'] == restoId);
        //favorites[name] = isFavorite; // Initialiser l'état du cœur
      }});
    });

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _sizeAnimation = Tween<double>(begin: 0, end: 30).animate(_controller);
    _colorAnimation = ColorTween(
      begin: AppColors.white,
      end: AppColors.primaryRed,
    ).animate(_controller);

    // Initialiser les favoris
    for (var restaurant in restaurants) {

      String name = restaurant["nomEtablissement"];

      String restoId = restaurant["restoId"]; // Assurez-vous que restoId est correctement défini


      bool isFavorite = favoriteRestos.any((fav) => fav['restaurantId'] == restoId);


      _controllers[name] = AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      );
      _scaleAnimations[name] = TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.5), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.5, end: 1.0), weight: 1),
      ]).animate(CurvedAnimation(
        parent: _controllers[name]!,
        curve: Curves.easeInOut,
      ));
    }

    // Initialiser _foodTypeAnimationControllers
    _foodTypeAnimationControllers = List.generate(
      foodTypes.length,
          (index) => AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      ),
    );

    _foodTypeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _foodTypeAnimations = List.generate(
      foodTypes.length,
          (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _foodTypeAnimationController,
          curve: Interval(
            (index / foodTypes.length) * 0.5,
            ((index + 1) / foodTypes.length) * 0.5,
            curve: Curves.easeOut,
          ),
        ),
      ),
    );

    // Initialiser l'animation des restaurants
    _restaurantAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _restaurantScaleAnimations = List.generate(
      restaurants.length,
          (index) => Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(
          parent: _restaurantAnimationController,
          curve: Interval(
            (index / restaurants.length) * 0.5,
            ((index + 1) / restaurants.length) * 0.5,
            curve: Curves.easeOut,
          ),
        ),
      ),
    );

    _restaurantOpacityAnimations = List.generate(
      restaurants.length,
          (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _restaurantAnimationController,
          curve: Interval(
            (index / restaurants.length) * 0.5,
            ((index + 1) / restaurants.length) * 0.5,
            curve: Curves.easeOut,
          ),
        ),
      ),
    );

    // Démarrer l'animation après un court délai
    Future.delayed(Duration(milliseconds: 100), () {
      _foodTypeAnimationController.forward();
    });

    // Simuler un chargement
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _foodTypeAnimationController.forward();
        _restaurantAnimationController.forward(); // Ajoutez cette ligne
      }
    });

  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    _foodTypeAnimationController.dispose();
    for (var controller in _foodTypeAnimationControllers) {
      controller.dispose();
    }
    _restaurantAnimationController.dispose(); // Ajoutez cette ligne
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    final favoriteState = Provider.of<FavoriteState>(context);
    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //"Bonjour, ${userName ?? "Chargement..."}",
              Text(
                  'Bonjour, ${userGender == "HOMME" ? 'Mr' : 'Mme'} ${userName ?? 'Chargement...'}',
                  style: AppTextStyles.body(size: "text4")),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(TablerIcons.map_pin_filled,
                      color: Colors.black, size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                    child: DefaultTextStyle(
                      style: AppTextStyles.body(size: "text5"),
                      child: Text(
                        '${userCurrentLoctaion ?? 'Localisation...'} ',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const Icon(TablerIcons.chevron_down,
                      color: Colors.black, size: 16),
                ],
              ),
            ],
          ),
        ),
        actions: [
          Builder(
            builder: (BuildContext context) {

              return GestureDetector(
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },
                child: const Padding(
                  padding: EdgeInsets.only(right: 15),
                  child: CircleAvatar(
                    backgroundImage: AssetImage('assets/images/profil.jpeg'),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _isLoading ? _buildLoadingContent() : _buildContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildShimmerSearchBar(),
        const SizedBox(height: 20),
        _buildShimmerText(),
        const SizedBox(height: 10),
        _buildShimmerGrid(),
        const SizedBox(height: 20),
        _buildShimmerCarousel(),
        const SizedBox(height: 20),
        _buildShimmerRestaurantsList(),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.itemsearchscreen,
                //arguments: restaurants,);
                arguments: {
                  //'foodType': foodTypes,
                  'restaurants': restaurants,
                },
              );
            },
            child: Row(
              children: [
                Expanded(
                  child: AbsorbPointer(
                      child:
                      buildSearchField(hintText: "Trouver un restaurant ou un plat")),
                ),
                //const SizedBox(width: 10),
                //const Icon(TablerIcons.adjustments_horizontal, size: 30),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        GradientText('Type de plats',
            style: AppTextStyles.body(size: "text4", fontWeight: "bold")),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 0,
            crossAxisSpacing: 10,
          ),
          itemCount: foodTypes.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.itemsearchscreen,
                    arguments: {
                      'foodType': foodTypes[index]["name"],
                      'restaurants': restaurants,
                    });
              },
              child: _buildFoodTypeItem(
                foodTypes[index]["name"]!,
                foodTypes[index]["image"]!,
                index,
              ),
            );
          },
        ),

        imagesPub.isNotEmpty
            ? CarouselSlider(
          options: CarouselOptions(
            aspectRatio: 18 / 9,
            viewportFraction: 1,
            enableInfiniteScroll: imagesPub.length > 1, // Désactive le défilement si une seule image
            autoPlay: imagesPub.length > 1, // Désactive l'auto-play si une seule image
            enlargeCenterPage: true,
            //enableInfiniteScroll: true,
            //autoPlay: true,
            autoPlayInterval: const Duration(seconds: 3),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            onPageChanged: (index, reason) {
              setState(() {
                currentIndex = index;
              });
            },
          ),
          items: imagesPub.map((image) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      image,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ) : const SizedBox(),


        imagesPub.length > 1
            ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: imagesPub.asMap().entries.map((entry) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: currentIndex == entry.key ? 10 : 5,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 2.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: currentIndex == entry.key
                    ? AppColors.primaryRed
                    : AppColors.lightGrey.withOpacity(0.8),
              ),
            );
          }).toList(),
        ) : const SizedBox(),

        const SizedBox(height: 20),
        _buildRestaurantsList(),
      ],
    );
  }

  Widget _buildRestaurantsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GradientText(
              'Restaurants',
              style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.lightGrey.withOpacity(0.3),
              ),
              child: Center(
                child: Text(
                  'Voir tout',
                  style: AppTextStyles.body(size: "text7"),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (restaurants.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(
                  top: 70.0), // Ajustez la valeur selon vos besoins
              child: Text(
                'Aucun restaurant disponible.',
                style: AppTextStyles.body(
                  size: "text5",
                  fontWeight: "bold",
                  color: Colors.grey,
                ),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: restaurants.length,
            itemBuilder: (context, index) {
              final restaurant = restaurants[index];
              //final logoPath = Endpoints.baseUrlFileServe + extractFileName(restaurant["logo"]);
              final logoPath = getFilePath(restaurant["logo"]);


              return Center(
                //AnimatedBuilder(
                /*animation: _restaurantAnimationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _restaurantScaleAnimations[index].value,
                  child: Opacity(
                    opacity: _restaurantOpacityAnimations[index].value,
                    child: child,
                  ),
                );
              },*/
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                          context, AppRoutes.restaurantsmenuscreen);
                    },
                    child: _buildRestaurantItem(
                      name: restaurant["name"] ?? "no name found",
                      image: logoPath,
                      restoId: restaurant["restoId"] ?? "no id found",
                    ),
                  ));
            },
          ),
      ],
    );
  }

  Widget _buildRestaurantItem({

    required String name,
    required String image,
    required String restoId,
  }) {
//    print('favoriteRestos: $favoriteRestos');
    final favoriteState = Provider.of<FavoriteState>(context);
   // final isCurrentlyFavorite = favoriteState;
    print('state $name ;${favoriteState.isFavorite(restoId)} ; $restoId');

    // Assuming favorites is a Map<String, dynamic>
    //final isFavorite = favorites.containsKey(name); // Check if the key exists
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  image,
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 150,
                      color: Colors.grey[300],
                      child: const Icon(Icons.error),
                    );
                  },
                ),


              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    favoriteState.toggleFavorite(restoId);

                    // Réinitialiser et démarrer l'animation
                    _controllers[name]?.reset();
                    _controllers[name]?.forward();
                  },

                  child: AnimatedBuilder(

                    animation: _controllers[name] ?? const AlwaysStoppedAnimation(0),
                    builder: (context, child) {
                      final scaleValue = _scaleAnimations[name]?.value ??
                          1.0; // Valeur par défaut à 1.0

                      return Transform.scale(
                        scale: scaleValue,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.black.withOpacity(0.5),
                          ),
                          child: Icon(
                            favoriteState.isFavorite(restoId)
                                ? TablerIcons.heart_filled
                                : TablerIcons.heart,
                            color:
                            favoriteState.isFavorite(restoId)
                                ? AppColors.primaryRed
                                : AppColors.white,
                            size: 20,
                          ),
                        ),
                      );
                    },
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
                name,
                style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  /* Text(
                    duration + ' | ',
                    style: AppTextStyles.body(color: Colors.grey),
                  ),*/
                  // const Icon(Icons.star, color: Colors.amber, size: 16),
                  /*Text(
                    ' $rating',
                    style: AppTextStyles.body(color: Colors.grey),
                  ),*/
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFoodTypeItem(String title, String imagePath, int index) {
    return AnimatedBuilder(
      animation: _foodTypeAnimations[index],
      builder: (context, child) {
        return Transform.scale(
          scale: _foodTypeAnimations[index].value,
          child: Opacity(
            opacity: _foodTypeAnimations[index].value,
            child: child,
          ),
        );
      },
      child: Column(
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: Image.asset(imagePath, fit: BoxFit.contain),
          ),
          const SizedBox(height: 5),
          Text(title, style: AppTextStyles.body(size: "text7")),
        ],
      ),
    );
  }

  Widget _buildShimmerSearchBar() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
      ),
    );
  }

  Widget _buildShimmerText() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 150,
        height: 20,
        color: Colors.white,
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 40,
                height: 10,
                color: Colors.white,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShimmerCarousel() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: double.infinity,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  Widget _buildShimmerRestaurantsList() {
    return Column(
      children: List.generate(3, (index) => _buildShimmerRestaurantItem()),
    );
  }

  Widget _buildShimmerRestaurantItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 150,
              height: 20,
              color: Colors.white,
            ),
            const SizedBox(height: 5),
            Container(
              width: 100,
              height: 15,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
