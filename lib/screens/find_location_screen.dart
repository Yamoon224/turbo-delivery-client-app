import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:turbodeliveryclient/config/env_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geocoding/geocoding.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class FindLocationScreen extends StatefulWidget {
  const FindLocationScreen({super.key});

  @override
  State<FindLocationScreen> createState() => _FindLocationScreenState();
}

class _FindLocationScreenState extends State<FindLocationScreen> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  bool isSearching = false;
  final String apiKey = EnvConfig.mapsApiKey;
  List<Prediction> predictions = [];
  String _currentAddress = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    searchFocusNode.dispose();
    super.dispose();
  }

  void searchPlaces(String query) async {
    if (query.isEmpty) {
      setState(() {
        predictions = [];
        isSearching = false;
      });
      return;
    }

    final url =
        Uri.parse('https://maps.googleapis.com/maps/api/place/autocomplete/json'
            '?input=$query'
            '&components=country:ci'
            '&key=$apiKey');

    try {
      final response = await http.get(url);
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        setState(() {
          predictions = (data['predictions'] as List)
              .map((p) => Prediction.fromJson(p))
              .toList();
        });
      }
    } catch (e) {
      print('Erreur de recherche: $e');
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _currentAddress =
              '${place.locality ?? ''}, ${place.subLocality ?? ''}';
        });
      }
    } catch (e) {
      setState(() {
        _currentAddress = 'Selectionner un lieux sur la carte';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextFormField(
          controller: searchController,
          focusNode: searchFocusNode,
          onChanged: (value) {
            setState(() {
              isSearching = value.isNotEmpty;
            });
            searchPlaces(value);
          },
          style: AppTextStyles.body(),
          decoration: InputDecoration(
            hintText: "Chercher par une ville, une rue, un quartier",
            filled: true,
            fillColor: AppColors.white,
            hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
            prefixIcon: const Icon(TablerIcons.search, size: 25),
            suffixIcon: isSearching ? _buildClearButton() : null,
            border: _buildInputBorder(),
            enabledBorder: _buildInputBorder(),
            focusedBorder: _buildInputBorder(),
            disabledBorder: _buildInputBorder(),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
                leading: const Icon(TablerIcons.current_location),
                title: Text(
                  'Utiliser ma position',
                  style: AppTextStyles.body(),
                ),
                onTap: () async {
                  LocationPermission permission =
                      await Geolocator.checkPermission();
                  if (permission == LocationPermission.denied ||
                      permission == LocationPermission.deniedForever) {
                    FocusScope.of(context).unfocus();

                    await Future.delayed(const Duration(milliseconds: 100));
                    final result = await Navigator.of(context)
                        .pushNamed(AppRoutes.locationpermissionscreen);
                    if (result == true) {
                      await _getCurrentLocation();
                      Navigator.pop(context, {'description': _currentAddress});
                    }
                  }
                }),
            if (predictions.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: predictions.length,
                  itemBuilder: (context, index) {
                    final prediction = predictions[index];
                    return ListTile(
                      leading: const Icon(TablerIcons.map_pin),
                      title: Text(
                        prediction.description ?? '',
                        style: AppTextStyles.body(),
                      ),
                      onTap: () async {
                        final placeId = prediction.placeId;
                        final detailsUrl = Uri.parse(
                            'https://maps.googleapis.com/maps/api/place/details/json'
                            '?place_id=$placeId'
                            '&fields=geometry'
                            '&key=$apiKey');

                        try {
                          final response = await http.get(detailsUrl);
                          final data = json.decode(response.body);

                          if (data['status'] == 'OK') {
                            final location =
                                data['result']['geometry']['location'];
                            final lat = location['lat'];
                            final lng = location['lng'];
                            print('Location: $lat, $lng');

                            searchController.text =
                                prediction.description ?? '';
                            setState(() {
                              predictions = [];
                              isSearching = false;
                            });
                            Navigator.pop(context, {
                              'address': searchController.text,
                              'latitude': lat,
                              'longitude': lng,
                              'description': prediction.description
                            });
                          }
                        } catch (e) {
                          print('Erreur de récupération des détails: $e');
                        }
                      },
                    );
                  },
                ),
              ),
            // Container(
            //   padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            //   decoration: BoxDecoration(
            //     color: AppColors.lightGreen.withOpacity(0.1),
            //     borderRadius: BorderRadius.circular(10),
            //   ),
            //   child: Column(
            //     children: [
            //       Text(
            //         "Si vous ne trouvez pas votre adresse",
            //         textAlign: TextAlign.center,
            //         style: AppTextStyles.body(size: "text7"),
            //       ),
            //       Row(
            //         mainAxisAlignment: MainAxisAlignment.center,
            //         children: [
            //           Text(
            //             "Rendez-vous sur la ",
            //             style: AppTextStyles.body(size: "text7"),
            //           ),
            //           GestureDetector(
            //             onTap: () async {
            //               try {
            //                 List<Location> locations =
            //                     await locationFromAddress(
            //                         searchController.text);
            //                 if (locations.isNotEmpty) {
            //                   Navigator.pop(context, {
            //                     'position': searchController.text,
            //                     'latitude': locations.first.latitude,
            //                     'longitude': locations.first.longitude,
            //                   });
            //                 }
            //               } catch (e) {
            //                 print('Erreur lors de la géolocalisation: $e');
            //                 Navigator.pop(context);
            //               }
            //             },
            //             child: GradientText(
            //               "Carte",
            //               style: AppTextStyles.body(size: "text7"),
            //             ),
            //           ),
            //         ],
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildClearButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          searchController.clear();
          isSearching = false;
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          height: 16,
          width: 16,
          decoration: const BoxDecoration(
            color: AppColors.mediumGrey,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(TablerIcons.x, size: 13, color: AppColors.white),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _buildInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: AppColors.lightGrey),
    );
  }
}
