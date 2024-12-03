// import 'package:flutter/material.dart';
// import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';

// import '../routes/app_routes.dart';
// import '../services/api_service.dart';
// import '../utils/app_text_styles.dart';
// import '../utils/appcolors.dart';
// import '../widgets/gradient_text.dart';
// import '../widgets/primary_button.dart';
// import '../repositories/user_repository.dart';
// import '../api/api_client.dart';

// class AddPositionScreen extends StatefulWidget {
//   const AddPositionScreen({super.key, required this.typePosition});

//   final String? typePosition;

//   @override
//   State<AddPositionScreen> createState() => _AddPositionScreenState();
// }

// class _AddPositionScreenState extends State<AddPositionScreen> {
//   // Ajout du contrôleur de Google Maps
//   GoogleMapController? mapController;
//   final ApiService _apiService = ApiService(UserRepository(ApiClient()));
//   List addressEnums = [];

//   // Position initiale de la carte (par exemple, Abidjan)
//   static const LatLng _center = LatLng(5.3364, -4.0267);

//   String addressText = "Chargement...";
//   Position? currentPosition;

//   bool isDragging = false; // Nouvelle variable pour suivre l'état du glissement

//   // Ajout des contrôleurs manquants
//   final TextEditingController etageController = TextEditingController();
//   final TextEditingController numeroPorteController = TextEditingController();
//   final TextEditingController nomBatimentController = TextEditingController();
//   final TextEditingController informationsSupplementairesController =
//       TextEditingController();

//   String? selectedOption; // Variable manquante pour l'option sélectionnée
//   String _currentAddress = ""; // Variable manquante pour l'adresse actuelle

//   @override
//   void initState() {
//     super.initState();
//     getAddressEnums();
//     _getCurrentLocation();
//   }

//   Future<void> getAddressEnums() async {
//     final response = await _apiService.getAddressEnums();
//     setState(() {
//       addressEnums = response;
//     });
//   }

//   Future<void> _getCurrentLocation() async {
//     try {
//       // Vérifier les permissions
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           return;
//         }
//       }

//       // Obtenir la position
//       Position position = await Geolocator.getCurrentPosition(
//           locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//       ));

//       // Obtenir l'adresse à partir des coordonnées
//       List<Placemark> placemarks =
//           await placemarkFromCoordinates(position.latitude, position.longitude);

//       if (placemarks.isNotEmpty) {
//         Placemark place = placemarks[0];
//         setState(() {
//           addressText = "${place.street}, ${place.locality}";
//           currentPosition = position;

//           // Déplacer la caméra vers la position actuelle
//           mapController?.animateCamera(CameraUpdate.newLatLng(
//               LatLng(position.latitude, position.longitude)));
//         });
//       }
//     } catch (e) {
//       setState(() {
//         addressText = "Impossible d'obtenir la position";
//       });
//     }
//   }

//   Future<void> _updateAddress(LatLng position) async {
//     try {
//       List<Placemark> placemarks =
//           await placemarkFromCoordinates(position.latitude, position.longitude);

//       if (placemarks.isNotEmpty) {
//         Placemark place = placemarks[0];
//         setState(() {
//           addressText = "${place.street}, ${place.locality}";
//           currentPosition = Position(
//             latitude: position.latitude,
//             longitude: position.longitude,
//             timestamp: DateTime.now(),
//             accuracy: 0,
//             altitude: 0,
//             altitudeAccuracy: 0,
//             heading: 0,
//             headingAccuracy: 0,
//             speed: 0,
//             speedAccuracy: 0,
//           );
//         });
//       }
//     } catch (e) {
//       setState(() {
//         addressText = "Impossible d'obtenir l'adresse";
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Scaffold(
//           appBar: AppBar(
//             title: const Text('Définir la position'),
//           ),
//           body: Scaffold(
//             body: Stack(
//               children: [
//                 // Remplacement de l'Image.asset par GoogleMap
//                 GoogleMap(
//                   initialCameraPosition: const CameraPosition(
//                     target: _center,
//                     zoom: 15.0,
//                   ),
//                   onMapCreated: (GoogleMapController controller) {
//                     mapController = controller;
//                   },
//                   onCameraMove: (_) {
//                     setState(() {
//                       isDragging = true;
//                       addressText = "...";
//                     });
//                   },
//                   onCameraIdle: () {
//                     setState(() {
//                       isDragging = false;
//                     });
//                     // Obtenir la position centrale de la carte
//                     mapController?.getVisibleRegion().then((bounds) {
//                       LatLng center = LatLng(
//                         (bounds.northeast.latitude +
//                                 bounds.southwest.latitude) /
//                             2,
//                         (bounds.northeast.longitude +
//                                 bounds.southwest.longitude) /
//                             2,
//                       );
//                       _updateAddress(center);
//                     });
//                   },
//                 ),
//                 // Ajout du champ de recherche
//                 Positioned(
//                   top: 16,
//                   left: 16,
//                   right: 16,
//                   child: GestureDetector(
//                     onTap: () async {
//                       final result = await Navigator.pushNamed(
//                               context, AppRoutes.findlocationscreen)
//                           as Map<String, dynamic>?;
//                       if (result != null) {
//                         setState(() {
//                           addressText = result['address'] as String;
//                           currentPosition = Position(
//                             latitude: result['latitude'] as double,
//                             longitude: result['longitude'] as double,
//                             timestamp: DateTime.now(),
//                             accuracy: 0,
//                             altitude: 0,
//                             altitudeAccuracy: 0,
//                             heading: 0,
//                             headingAccuracy: 0,
//                             speed: 0,
//                             speedAccuracy: 0,
//                           );
//                           // Déplacer la caméra vers la nouvelle position
//                           mapController?.animateCamera(
//                             CameraUpdate.newLatLng(
//                               LatLng(
//                                 result['latitude'] as double,
//                                 result['longitude'] as double,
//                               ),
//                             ),
//                           );
//                         });
//                       }
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 16, vertical: 12),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(15),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.1),
//                             blurRadius: 4,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Row(
//                         children: [
//                           const Icon(
//                             TablerIcons.search,
//                             color: Colors.grey,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             'Rechercher une position',
//                             style:
//                                 AppTextStyles.body(color: AppColors.mediumGrey),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),

//                 Positioned(
//                   left: 213,
//                   top: 128,
//                   child: Column(
//                     children: [
//                       AnimatedContainer(
//                         duration: const Duration(milliseconds: 200),
//                         decoration: BoxDecoration(
//                           boxShadow: isDragging
//                               ? [
//                                   BoxShadow(
//                                     color: Colors.grey.withOpacity(0.3),
//                                     blurRadius: 8,
//                                     offset: const Offset(0, 4),
//                                   ),
//                                 ]
//                               : [],
//                         ),
//                         child: ShaderMask(
//                           shaderCallback: (Rect bounds) {
//                             return const LinearGradient(
//                               colors: [Color(0xFF00D685), Color(0xFF3BB346)],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ).createShader(bounds);
//                           },
//                           child: const Icon(
//                             TablerIcons.map_pin_filled,
//                             size: 25,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       Container(
//                         height: 66,
//                         width: 144,
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: AppColors.white,
//                           borderRadius: BorderRadius.circular(15),
//                           boxShadow: [
//                             BoxShadow(
//                               color: AppColors.mediumGrey.withOpacity(0.2),
//                               offset: const Offset(0, 2),
//                               blurRadius: 2,
//                               spreadRadius: 1,
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Column(
//                               children: [
//                                 Text(
//                                   addressText,
//                                   style: AppTextStyles.body(fontWeight: 'bold'),
//                                   textAlign: TextAlign.center,
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ],
//                             ),
//                             GestureDetector(
//                               onTap: () {
//                                 showModalBottomSheet(
//                                   context: context,
//                                   isScrollControlled: true,
//                                   backgroundColor: Colors.transparent,
//                                   builder: (context) => StatefulBuilder(
//                                     builder: (BuildContext context,
//                                         StateSetter setModalState) {
//                                       return DraggableScrollableSheet(
//                                         initialChildSize: 0.43,
//                                         minChildSize: 0.43,
//                                         maxChildSize: 0.8,
//                                         builder: (context, scrollController) {
//                                           return Container(
//                                             decoration: const BoxDecoration(
//                                               color: Colors.white,
//                                               borderRadius:
//                                                   BorderRadius.vertical(
//                                                       top: Radius.circular(15)),
//                                             ),
//                                             child: ListView(
//                                               controller: scrollController,
//                                               padding: const EdgeInsets.all(20),
//                                               children: [
//                                                 Align(
//                                                   alignment:
//                                                       Alignment.centerLeft,
//                                                   child: GradientText(
//                                                     'Où devons nous livrer',
//                                                     style: AppTextStyles.body(
//                                                         size: 'text4',
//                                                         fontWeight: "bold"),
//                                                   ),
//                                                 ),
//                                                 const SizedBox(height: 16),
//                                                 Row(
//                                                   children: [
//                                                     ShaderMask(
//                                                       shaderCallback:
//                                                           (Rect bounds) {
//                                                         return AppColors
//                                                             .linearGradient
//                                                             .createShader(
//                                                                 bounds);
//                                                       },
//                                                       child: const Icon(
//                                                         TablerIcons
//                                                             .map_pin_filled,
//                                                         color: Colors.red,
//                                                         size: 20,
//                                                       ),
//                                                     ),
//                                                     const SizedBox(width: 8),
//                                                     Expanded(
//                                                       child: Column(
//                                                         crossAxisAlignment:
//                                                             CrossAxisAlignment
//                                                                 .start,
//                                                         children: [
//                                                           Text(
//                                                             addressText,
//                                                             style: AppTextStyles
//                                                                 .body(
//                                                                     size:
//                                                                         'text5'),
//                                                           ),
//                                                           Text(
//                                                             'Position actuelle',
//                                                             style: AppTextStyles.body(
//                                                                 color: AppColors
//                                                                     .mediumGrey),
//                                                           ),
//                                                         ],
//                                                       ),
//                                                     ),
//                                                     SizedBox(
//                                                       height: 30,
//                                                       child: ElevatedButton(
//                                                         onPressed: () {
//                                                           // Navigator.pushNamed(
//                                                           //     context,
//                                                           //     AppRoutes
//                                                           //         .addpositionscreen);
//                                                           Navigator.pop(
//                                                               context);
//                                                         },
//                                                         style: ElevatedButton
//                                                             .styleFrom(
//                                                           elevation: 0,
//                                                           padding:
//                                                               EdgeInsets.zero,
//                                                           shadowColor: Colors
//                                                               .transparent,
//                                                           overlayColor: Colors
//                                                               .transparent,
//                                                           backgroundColor:
//                                                               Colors.grey[200],
//                                                           foregroundColor:
//                                                               Colors.black,
//                                                         ),
//                                                         child: Text('Modifier',
//                                                             style: AppTextStyles
//                                                                 .body(
//                                                                     size:
//                                                                         'text7')),
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                                 const SizedBox(height: 16),
//                                                 Align(
//                                                   alignment:
//                                                       Alignment.centerLeft,
//                                                   child: GradientText(
//                                                     "Précisez l'endroit",
//                                                     style: AppTextStyles.body(
//                                                         size: 'text4',
//                                                         fontWeight: "bold"),
//                                                   ),
//                                                 ),
//                                                 GridView.count(
//                                                   crossAxisCount: 2,
//                                                   shrinkWrap: true,
//                                                   physics:
//                                                       const NeverScrollableScrollPhysics(),
//                                                   mainAxisSpacing: 20,
//                                                   crossAxisSpacing: 20,
//                                                   childAspectRatio: 3.4,
//                                                   padding: const EdgeInsets
//                                                       .symmetric(vertical: 16),
//                                                   children: [
//                                                     _buildOptionButton(
//                                                       TablerIcons.home,
//                                                       addressEnums[0],
//                                                       setModalState,
//                                                     ),
//                                                     _buildOptionButton(
//                                                       TablerIcons.building,
//                                                       addressEnums[1],
//                                                       setModalState,
//                                                     ),
//                                                     _buildOptionButton(
//                                                       TablerIcons.devices_2,
//                                                       addressEnums[2],
//                                                       setModalState,
//                                                     ),
//                                                     _buildOptionButton(
//                                                       TablerIcons.books,
//                                                       addressEnums[3],
//                                                       setModalState,
//                                                     ),
//                                                   ],
//                                                 ),
//                                                 selectedOption == null
//                                                     ? const SizedBox()
//                                                     : const Divider(),
//                                                 if (selectedOption != null) ...[
//                                                   const SizedBox(height: 16),
//                                                   if (selectedOption ==
//                                                           'Maison' ||
//                                                       selectedOption ==
//                                                           'Appartement' ||
//                                                       selectedOption ==
//                                                           'Bureau') ...[
//                                                     _buildTextField('Etage',
//                                                         etageController),
//                                                     const SizedBox(height: 16),
//                                                     _buildTextField(
//                                                         'Numéro de porte',
//                                                         numeroPorteController),
//                                                     const SizedBox(height: 16),
//                                                   ],
//                                                   if (selectedOption ==
//                                                           'Appartement' ||
//                                                       selectedOption ==
//                                                           'Bureau') ...[
//                                                     _buildTextField(
//                                                         'Nom du bâtiment',
//                                                         nomBatimentController),
//                                                     const SizedBox(height: 16),
//                                                   ],
//                                                   _buildTextField(
//                                                       'Informations supplémentaires',
//                                                       informationsSupplementairesController,
//                                                       maxLines: 3),
//                                                 ],
//                                                 const SizedBox(height: 24),
//                                                 PrimaryButton(
//                                                   text:
//                                                       'Enregistrer l\'adresse',
//                                                   onPressed: () {
//                                                     Navigator.pop(context);
//                                                   },
//                                                 ),
//                                               ],
//                                             ),
//                                           );
//                                         },
//                                       );
//                                     },
//                                   ),
//                                 );
//                               },
//                               child: GradientText(
//                                 'Utiliser ce point',
//                                 style: AppTextStyles.body(size: 'text7'),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         Positioned(
//           left: 0,
//           right: 0,
//           bottom: 0,
//           child: Container(
//             padding: const EdgeInsets.all(16),
//             decoration: const BoxDecoration(
//               color: Colors.transparent,
//             ),
//             child: PrimaryButton(
//               onPressed: () {
//                 Navigator.of(context).pop({
//                   'type': widget.typePosition,
//                   'position': addressText,
//                   'latitude': currentPosition?.latitude,
//                   'longitude': currentPosition?.longitude,
//                 });
//               },
//               text: 'Continuer',
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTextField(String label, TextEditingController controller,
//       {int maxLines = 1}) {
//     return TextField(
//       controller: controller,
//       maxLines: maxLines,
//       style: AppTextStyles.body(color: AppColors.black),
//       decoration: InputDecoration(
//         hintText: label,
//         hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
//         filled: true,
//         fillColor: AppColors.textFieldColor,
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide.none,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide.none,
//         ),
//       ),
//     );
//   }

//   // Mettez à jour la méthode _buildOptionButton
//   Widget _buildOptionButton(
//       IconData icon, String label, StateSetter setModalState) {
//     bool isSelected = selectedOption == label;
//     return GestureDetector(
//       onTap: () {
//         setModalState(() {
//           selectedOption = label;
//         });
//         setState(() {
//           // Mettre à jour également l'état principal si nécessaire
//           selectedOption = label;
//         });
//       },
//       child: Container(
//         height: 50,
//         decoration: BoxDecoration(
//           color: isSelected ? null : AppColors.textFieldColor,
//           gradient: isSelected ? AppColors.linearGradient : null,
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               icon,
//               size: 20,
//               color: isSelected ? Colors.white : Colors.black,
//             ),
//             const SizedBox(width: 10),
//             Text(
//               label,
//               style: AppTextStyles.body(
//                 fontWeight: 'bold',
//                 color: isSelected ? Colors.white : Colors.black,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     etageController.dispose();
//     numeroPorteController.dispose();
//     nomBatimentController.dispose();
//     informationsSupplementairesController.dispose();
//     mapController?.dispose();
//     super.dispose();
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../repositories/user_repository.dart';
import '../api/api_client.dart';

class AddPositionScreen extends StatefulWidget {
  const AddPositionScreen({super.key, required this.typePosition});

  final String? typePosition;

  @override
  State<AddPositionScreen> createState() => _AddPositionScreenState();
}

class _AddPositionScreenState extends State<AddPositionScreen> {
  // Ajout du contrôleur de Google Maps
  GoogleMapController? mapController;
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  List addressEnums = [];

  // Position initiale de la carte (par exemple, Abidjan)
  static const LatLng _center = LatLng(5.3364, -4.0267);

  String addressText = "Chargement...";
  Position? currentPosition;

  bool isDragging = false; // Nouvelle variable pour suivre l'état du glissement

  // Ajout des contrôleurs manquants
  final TextEditingController etageController = TextEditingController();
  final TextEditingController numeroPorteController = TextEditingController();
  final TextEditingController nomBatimentController = TextEditingController();
  final TextEditingController informationsSupplementairesController =
      TextEditingController();

  String? selectedOption; // Variable manquante pour l'option sélectionnée
  String _currentAddress = ""; // Variable manquante pour l'adresse actuelle

  // Ajout d'une variable pour suivre si une adresse a été enregistrée
  bool isAddressRegistered = false;

  @override
  void initState() {
    super.initState();
    getAddressEnums();
    _getCurrentLocation();
  }

  Future<void> getAddressEnums() async {
    final response = await _apiService.getAddressEnums();
    setState(() {
      addressEnums = response;
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        currentPosition = position;
        // Mettre à jour la caméra immédiatement après avoir obtenu la position
        if (mapController != null) {
          mapController!.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(position.latitude, position.longitude),
              15.0,
            ),
          );
        }
      });

      await _updateAddress(LatLng(position.latitude, position.longitude));
    } catch (e) {
      setState(() {
        addressText = "Impossible d'obtenir la position";
      });
    }
  }

  Future<void> _updateAddress(LatLng position) async {
    try {
      setState(() {
        addressText = "Chargement...";
      });

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String address = '';

        if (place.street?.isNotEmpty ?? false) address += place.street!;
        if (place.locality?.isNotEmpty ?? false) {
          if (address.isNotEmpty) address += ', ';
          address += place.locality!;
        }

        setState(() {
          addressText = address.isNotEmpty ? address : "Adresse non trouvée";
        });
      }
    } catch (e) {
      setState(() {
        addressText = "Erreur lors de la récupération de l'adresse";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Définir la position'),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _center,
              zoom: 15.0,
            ),
            onMapCreated: (GoogleMapController controller) {
              mapController = controller;
            },
            onCameraMove: (_) {
              setState(() {
                isDragging = true;
                addressText = "...";
              });
            },
            onCameraIdle: () {
              setState(() {
                isDragging = false;
              });
              // Obtenir la position centrale de la carte
              mapController?.getVisibleRegion().then((bounds) {
                LatLng center = LatLng(
                  (bounds.northeast.latitude + bounds.southwest.latitude) / 2,
                  (bounds.northeast.longitude + bounds.southwest.longitude) / 2,
                );
                _updateAddress(center);
              });
            },
          ),
          // Ajout du champ de recherche
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: GestureDetector(
              onTap: () async {
                final result = await Navigator.pushNamed(
                        context, AppRoutes.findlocationscreen)
                    as Map<String, dynamic>?;
                if (result != null) {
                  setState(() {
                    addressText = result['address'] as String;
                    currentPosition = Position(
                      latitude: result['latitude'] as double,
                      longitude: result['longitude'] as double,
                      timestamp: DateTime.now(),
                      accuracy: 0,
                      altitude: 0,
                      altitudeAccuracy: 0,
                      heading: 0,
                      headingAccuracy: 0,
                      speed: 0,
                      speedAccuracy: 0,
                    );
                    // Déplacer la caméra vers la nouvelle position
                    mapController?.animateCamera(
                      CameraUpdate.newLatLng(
                        LatLng(
                          result['latitude'] as double,
                          result['longitude'] as double,
                        ),
                      ),
                    );
                  });
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      TablerIcons.search,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Rechercher une position',
                      style: AppTextStyles.body(color: AppColors.mediumGrey),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            left: 213,
            top: 128,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    boxShadow: isDragging
                        ? [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        colors: [Color(0xFF00D685), Color(0xFF3BB346)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds);
                    },
                    child: const Icon(
                      TablerIcons.map_pin_filled,
                      size: 25,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 66,
                  width: 144,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mediumGrey.withOpacity(0.2),
                        offset: const Offset(0, 2),
                        blurRadius: 2,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text(
                            addressText,
                            style: AppTextStyles.body(fontWeight: 'bold'),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => StatefulBuilder(
                              builder: (BuildContext context,
                                  StateSetter setModalState) {
                                return DraggableScrollableSheet(
                                  initialChildSize: 0.43,
                                  minChildSize: 0.43,
                                  maxChildSize: 0.8,
                                  builder: (context, scrollController) {
                                    return Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(15)),
                                      ),
                                      child: ListView(
                                        controller: scrollController,
                                        padding: const EdgeInsets.all(20),
                                        children: [
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: GradientText(
                                              'Où devons nous livrer',
                                              style: AppTextStyles.body(
                                                  size: 'text4',
                                                  fontWeight: "bold"),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          Row(
                                            children: [
                                              ShaderMask(
                                                shaderCallback: (Rect bounds) {
                                                  return AppColors
                                                      .linearGradient
                                                      .createShader(bounds);
                                                },
                                                child: const Icon(
                                                  TablerIcons.map_pin_filled,
                                                  color: Colors.red,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      addressText,
                                                      style: AppTextStyles.body(
                                                          size: 'text5'),
                                                    ),
                                                    Text(
                                                      'Position actuelle',
                                                      style: AppTextStyles.body(
                                                          color: AppColors
                                                              .mediumGrey),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                height: 30,
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    // Navigator.pushNamed(
                                                    //     context,
                                                    //     AppRoutes
                                                    //         .addpositionscreen);
                                                    Navigator.pop(context);
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    elevation: 0,
                                                    padding: EdgeInsets.zero,
                                                    shadowColor:
                                                        Colors.transparent,
                                                    overlayColor:
                                                        Colors.transparent,
                                                    backgroundColor:
                                                        Colors.grey[200],
                                                    foregroundColor:
                                                        Colors.black,
                                                  ),
                                                  child: Text('Modifier',
                                                      style: AppTextStyles.body(
                                                          size: 'text7')),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 16),
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: GradientText(
                                              "Précisez l'endroit",
                                              style: AppTextStyles.body(
                                                  size: 'text4',
                                                  fontWeight: "bold"),
                                            ),
                                          ),
                                          GridView.count(
                                            crossAxisCount: 2,
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            mainAxisSpacing: 20,
                                            crossAxisSpacing: 20,
                                            childAspectRatio: 3.4,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 16),
                                            children: [
                                              _buildOptionButton(
                                                TablerIcons.home,
                                                addressEnums[0],
                                                setModalState,
                                              ),
                                              _buildOptionButton(
                                                TablerIcons.building,
                                                addressEnums[1],
                                                setModalState,
                                              ),
                                              _buildOptionButton(
                                                TablerIcons.devices_2,
                                                addressEnums[2],
                                                setModalState,
                                              ),
                                              _buildOptionButton(
                                                TablerIcons.books,
                                                addressEnums[3],
                                                setModalState,
                                              ),
                                            ],
                                          ),
                                          selectedOption == null
                                              ? const SizedBox()
                                              : const Divider(),
                                          if (selectedOption != null) ...[
                                            const SizedBox(height: 16),
                                            if (selectedOption == 'Maison' ||
                                                selectedOption ==
                                                    'Appartement' ||
                                                selectedOption == 'Bureau') ...[
                                              _buildTextField(
                                                  'Etage', etageController),
                                              const SizedBox(height: 16),
                                              _buildTextField('Numéro de porte',
                                                  numeroPorteController),
                                              const SizedBox(height: 16),
                                            ],
                                            if (selectedOption ==
                                                    'Appartement' ||
                                                selectedOption == 'Bureau') ...[
                                              _buildTextField('Nom du bâtiment',
                                                  nomBatimentController),
                                              const SizedBox(height: 16),
                                            ],
                                            _buildTextField(
                                                'Informations supplémentaires',
                                                informationsSupplementairesController,
                                                maxLines: 3),
                                          ],
                                          const SizedBox(height: 24),
                                          PrimaryButton(
                                            text: 'Enregistrer l\'adresse',
                                            onPressed: () {
                                              setState(() {
                                                isAddressRegistered = true;
                                              });
                                              Navigator.pop(context);
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          );
                        },
                        child: GradientText(
                          'Utiliser ce point',
                          style: AppTextStyles.body(size: 'text7'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Modification du bouton Continuer
          if (isAddressRegistered)
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: PrimaryButton(
                  onPressed: () {
                    Navigator.of(context).pop({
                      'type': widget.typePosition,
                      'position': addressText,
                      'latitude': currentPosition?.latitude,
                      'longitude': currentPosition?.longitude,
                    });
                  },
                  text: 'Continuer',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: AppTextStyles.body(color: AppColors.black),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
        filled: true,
        fillColor: AppColors.textFieldColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // Mettez à jour la méthode _buildOptionButton
  Widget _buildOptionButton(
      IconData icon, String label, StateSetter setModalState) {
    bool isSelected = selectedOption == label;
    return GestureDetector(
      onTap: () {
        setModalState(() {
          selectedOption = label;
        });
        setState(() {
          // Mettre à jour également l'état principal si nécessaire
          selectedOption = label;
        });
      },
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? null : AppColors.textFieldColor,
          gradient: isSelected ? AppColors.linearGradient : null,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? Colors.white : Colors.black,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: AppTextStyles.body(
                fontWeight: 'bold',
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    etageController.dispose();
    numeroPorteController.dispose();
    nomBatimentController.dispose();
    informationsSupplementairesController.dispose();
    mapController?.dispose();
    super.dispose();
  }
}
