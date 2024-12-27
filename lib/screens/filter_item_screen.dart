import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../api/api_client.dart';
import '../models/restaurant_model.dart';
import '../repositories/user_repository.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../widgets/secondary_button.dart';
import '../models/dish_type_model.dart';
import '../utils/get_file_path.dart';

class FilterItemScreen extends StatefulWidget {
  const FilterItemScreen({super.key});

  @override
  State<FilterItemScreen> createState() => _FilterItemScreenState();
}

class _FilterItemScreenState extends State<FilterItemScreen> {
  final apiService = ApiService(UserRepository(ApiClient()));

  // Variables
  int? _selectedIndex;
  List<DishTypeModel> foodTypes = [];
  List<DishTypeModel> availableFoodTypes = [];

  int minPrice = 0;
  int maxPrice = 10000;
  double _currentSliderValue = 0;
  int priceRange = 50;

  String? startAddress;
  String? endAddress;

  List<String> communes = [];
  final uniqueCommunes = <String>{};
  String? selectedCommune;

  List<RestaurantModel> restaurantsDispo = []; //On server
  List<RestaurantModel> originalRestaurants = [];
  List<RestaurantModel> filteredRestaurants = [];
  List<RestaurantModel> selectedRestaurants = [];

  Map<String, String> restaurantCommunes = {};

  List<String> restaurantId = [];
  bool isLoading = false; //remettre true;

  @override
  void initState() {
    super.initState();
    getFoodType();
    getListOfRestaurants();
    _fetchAndProcessPrices();
    _currentSliderValue = (minPrice + maxPrice) / 2.0;
  }

  Future<void> getFoodType() async {
    try {
      final foodTypeApi = await apiService.getFoodType();
      setState(() {
        foodTypes = foodTypeApi;
        availableFoodTypes = foodTypeApi;
      });
    } catch (e) {
      debugPrint('Erreur lors du chargement des types de plats: $e');
    }
  }

  // Store restaurants with their communes
  Future<void> getListOfRestaurants() async {
    try {
      print("**********getlistofresto  filtre**************");
      final getListOfRestaurantsApi = await apiService.getListOfRestaurants();
      //print(getListOfRestaurantsApi);

      setState(() {
        // Récupérer les id  à partir de l'API
        restaurantId = getListOfRestaurantsApi
            .map((restaurant) {
              return restaurant.id as String? ?? '';
            })
            .toSet()
            .toList();

        // Récupérer les communes uniques à partir de l'API
        communes = getListOfRestaurantsApi
            .map((restaurant) {
              return restaurant.commune as String? ?? '';
            })
            .toSet()
            .toList();

        // Récupérer les restaurants disponibles et leurs communes
        restaurantsDispo = getListOfRestaurantsApi.map((restaurant) {
          final restaurantId = restaurant.id as String? ?? '';
          final restaurantName = restaurant.nomEtablissement;
          final restaurantCommune = restaurant.commune;
          restaurantCommunes[restaurantName] = restaurantCommune;
          return restaurant;
        }).toList();

        // Initialiser la liste des restaurants filtrés
        filteredRestaurants = List.from(restaurantsDispo);
      });

      //print("Restaurants successfully fetched: $restaurantsDispo");
    } catch (error) {
      print("Error while fetching restaurants: $error");
    }
  }

  Future<void> _fetchAndProcessPrices() async {
    final prices = await apiService.allPrice() as List<int>;

    if (prices.isNotEmpty) {
      minPrice = prices.reduce((min, current) => min < current ? min : current);
      maxPrice = prices.reduce((max, current) => max > current ? max : current);
      _currentSliderValue = maxPrice.toDouble();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Filtrer'),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientText(
                    'Type de plat',
                    style:
                        AppTextStyles.body(size: 'text4', fontWeight: 'bold'),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: availableFoodTypes.length,
                      itemBuilder: (context, index) {
                        final type = availableFoodTypes[index];
                        final imagePath = getFilePathErp(type.pictureUrl ?? '');
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedIndex =
                                  _selectedIndex == index ? null : index;
                            });
                          },
                          child: Column(
                            children: [
                              Container(
                                height: _selectedIndex == index ? 65 : 60,
                                width: _selectedIndex == index ? 65 : 60,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  gradient: _selectedIndex == index
                                      ? AppColors.linearGradient
                                      : null,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(13),
                                        image: DecorationImage(
                                          image: NetworkImage(imagePath),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              _selectedIndex != index
                                  ? Text(
                                      type.libelle.length > 5
                                          ? '${type.libelle.toLowerCase().substring(0, 5)}...'
                                          : type.libelle.toLowerCase(),
                                      style: AppTextStyles.body(size: "text7"),
                                    )
                                  : Container(
                                      margin: const EdgeInsets.only(top: 5),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        gradient: AppColors.linearGradient,
                                      ),
                                      child: Text(
                                        type.libelle.toLowerCase(),
                                        style: AppTextStyles.body(
                                          size: "text7",
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  GradientText(
                    'Adresse',
                    style:
                        AppTextStyles.body(size: 'text4', fontWeight: 'bold'),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: PopupMenuButton<String>(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            position: PopupMenuPosition.under,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              child: Row(
                                children: [
                                  Text(
                                    selectedCommune ??
                                        'Sélectionnez une commune',
                                    style: AppTextStyles.body(
                                      color: selectedCommune != null
                                          ? Colors.black
                                          : Colors.grey,
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    TablerIcons.chevron_down,
                                    color: Colors.grey[600],
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                            itemBuilder: (BuildContext context) {
                              return communes.map((String commune) {
                                return PopupMenuItem<String>(
                                  value: commune,
                                  child: Text(commune,
                                      style: AppTextStyles.body()),
                                );
                              }).toList();
                            },
                            onSelected: (String value) {
                              setState(() {
                                selectedCommune = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  // const SizedBox(height: 10),
                  // Container(
                  //   padding: const EdgeInsets.symmetric(
                  //       vertical: 10, horizontal: 15),
                  //   decoration: BoxDecoration(
                  //     color: AppColors.white,
                  //     borderRadius: BorderRadius.circular(15),
                  //     border: Border.all(color: AppColors.lightGrey),
                  //   ),
                  //   child: Row(
                  //     children: [
                  //       Icon(
                  //         TablerIcons.map_pin_filled,
                  //         color: Colors.grey[600],
                  //         size: 20,
                  //       ),
                  //       const SizedBox(width: 10),
                  //       Text(
                  //         'Chercher sur map',
                  //         style: AppTextStyles.body(),
                  //       ),
                  //       const Spacer(),
                  //       Icon(
                  //         TablerIcons.chevron_down,
                  //         color: Colors.grey[600],
                  //         size: 20,
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  const SizedBox(height: 20),
                  GradientText(
                    'Prix',
                    style:
                        AppTextStyles.body(size: 'text4', fontWeight: 'bold'),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        Visibility(
                          // Utilisez Visibility pour masquer/afficher les prix
                          visible: minPrice != null && maxPrice != null,
                          replacement:
                              const Center(child: CircularProgressIndicator()),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('$minPrice F CFA'),
                              Text('$maxPrice F CFA'),
                            ],
                          ), // Affichez un indicateur de chargement pendant le chargement
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackShape: const GradientRectSliderTrackShape(),
                            thumbShape: GradientSliderThumb(),
                            overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 24.0),
                            inactiveTrackColor: Colors.white,
                          ),
                          child: Slider(
                            value: _currentSliderValue,
                            min: (minPrice ?? 0)
                                .toDouble(), // Convertissez minPrice en double
                            max: (maxPrice ?? 0)
                                .toDouble(), // Convertissez maxPrice en double
                            divisions: null,
                            onChanged: (double value) {
                              setState(() {
                                _currentSliderValue = value;
                              });
                            },
                          ),
                        ),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 5, horizontal: 10),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: GradientText(
                              '${_currentSliderValue.round()} F CFA',
                              style: AppTextStyles.body(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GradientText(
                    'Restaurant',
                    style:
                        AppTextStyles.body(size: 'text4', fontWeight: 'bold'),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: restaurantsDispo.where((restaurant) {
                      // Filter restaurants based on selected commune
                      final restaurantCommune =
                          restaurantCommunes[restaurant.nomEtablissement] ??
                              ''; // Get commune for the restaurant
                      return selectedCommune == null ||
                          restaurantCommune == selectedCommune;
                    }).map((restaurant) {
                      final isSelected =
                          selectedRestaurants.contains(restaurant);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedRestaurants.remove(restaurant);
                            } else {
                              selectedRestaurants.add(restaurant);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryRed
                                : Colors.grey[200],
                            borderRadius: BorderRadius.circular(25),
                            gradient:
                                isSelected ? AppColors.linearGradient : null,
                          ),
                          child: Text(
                            restaurant.nomEtablissement,
                            style: AppTextStyles.body(
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    text: 'Réinitialiser',
                    onPressed: () {
                      setState(() {
                        startAddress = null;
                        endAddress = null;
                        _currentSliderValue = (minPrice + maxPrice) / 2;
                        selectedRestaurants.clear();
                        selectedCommune = null;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    text: 'Appliquer',
                    onPressed: () async {
                      final Map<String, dynamic> filterData = {
                        /*'startAddress': startAddress,
                      'endAddress': endAddress,*/
                        'restoId': selectedRestaurants
                            .map((restaurant) => restaurant.id)
                            .toList(), //'restaurants': selectedRestaurants,
                        'address':
                            selectedCommune, //'commune': selectedCommune,
                        'priceStart': minPrice,
                        'priceEnd': _currentSliderValue.round(),
                        'collectionId': _selectedIndex != null
                            ? foodTypes[_selectedIndex!].id
                            : null, // 'foodType'
                      };
                      print("lets go $filterData");
                      try {
                        final platsFiltres =
                            await apiService.filterFood(filterData);
                        Navigator.of(context)
                            .pop(platsFiltres); // Renvoyer les plats filtrés
                      } catch (e) {
                        print('Erreur lors du filtrage des plats $e');
                        // Navigator.of(context)
                        //     .pop(null);
                        Navigator.of(context).pop({
                          "restaurants":
                              selectedRestaurants[0].nomEtablissement,
                          "type": _selectedIndex != null
                              ? foodTypes[_selectedIndex!].libelle
                              : null,
                          "priceStart": minPrice,
                          "priceEnd": _currentSliderValue.round(),
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class GradientRectSliderTrackShape extends SliderTrackShape {
  const GradientRectSliderTrackShape();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    if (sliderTheme.trackHeight == 0) {
      return;
    }

    final Rect trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );

    // Rayon pour les coins arrondis
    final double radius = trackRect.height / 2;

    // Dessiner la partie inactive en blanc avec des coins arrondis
    final Paint inactivePaint = Paint()..color = Colors.grey[300]!;
    final RRect inactiveRRect =
        RRect.fromRectAndRadius(trackRect, Radius.circular(radius));
    context.canvas.drawRRect(inactiveRRect, inactivePaint);

    // Dessiner la partie active avec le dégradé et des coins arrondis
    final activeTrackRect = Rect.fromLTRB(
      trackRect.left,
      trackRect.top,
      thumbCenter.dx,
      trackRect.bottom,
    );

    final Paint activePaint = Paint()
      ..shader = AppColors.linearGradient.createShader(activeTrackRect);

    final RRect activeRRect = RRect.fromRectAndCorners(
      activeTrackRect,
      topLeft: Radius.circular(radius),
      bottomLeft: Radius.circular(radius),
      topRight: Radius.circular(radius),
      bottomRight: Radius.circular(radius),
    );

    context.canvas.drawRRect(activeRRect, activePaint);
  }

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight!;
    final double trackLeft = offset.dx;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }
}

class GradientSliderThumb extends SliderComponentShape {
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size.fromRadius(12);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final paint = Paint()
      ..shader = AppColors.linearGradient.createShader(
        Rect.fromCenter(
          center: center,
          width: 24,
          height: 24,
        ),
      )
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 12, paint);
  }
}
