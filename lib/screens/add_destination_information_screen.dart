import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class AddDestinationInformationScreen extends StatefulWidget {
  const AddDestinationInformationScreen({super.key});

  @override
  State<AddDestinationInformationScreen> createState() =>
      _AddDestinationInformationScreenState();
}

class _AddDestinationInformationScreenState
    extends State<AddDestinationInformationScreen> {
  String? selectedOption;
  TextEditingController etageController = TextEditingController();
  TextEditingController numeroPorteController = TextEditingController();
  TextEditingController nomBatimentController = TextEditingController();
  TextEditingController informationsSupplementairesController =
      TextEditingController();
  GoogleMapController? mapController;
  static const LatLng _defaultLocation = LatLng(5.3364, -4.0267); // Abidjan
  Position? _currentPosition;
  LatLng? _markerPosition;
  String _currentAddress = 'Chargement...';
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() {
        _currentPosition = position;
        _markerPosition = LatLng(position.latitude, position.longitude);
      });

      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(position.latitude, position.longitude),
              zoom: 15,
            ),
          ),
        );
      }

      await _updateAddress(LatLng(position.latitude, position.longitude));
    } catch (e) {
      print("Erreur lors de l'obtention de la position: $e");
    }
  }

  Future<void> _updateAddress(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _currentAddress = '${place.street}, ${place.locality}';
        });
      }
    } catch (e) {
      print("Erreur lors de l'obtention de l'adresse: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Image qui s'étend sur tout l'écran
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition != null
                  ? LatLng(
                      _currentPosition!.latitude, _currentPosition!.longitude)
                  : _defaultLocation,
              zoom: 15,
            ),
            onMapCreated: (GoogleMapController controller) {
              mapController = controller;
            },
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            onCameraMoveStarted: () {
              setState(() {
                _isDragging = true;
              });
            },
            onCameraMove: (CameraPosition position) {
              setState(() {
                _markerPosition = position.target;
              });
            },
            onCameraIdle: () {
              setState(() {
                _isDragging = false;
              });
              if (_markerPosition != null) {
                _updateAddress(_markerPosition!);
              }
            },
          ),

          if (_markerPosition != null && !_isDragging)
            Positioned.fill(
              child: CustomMarker(
                markerPosition: _markerPosition!,
                address: _currentAddress,
              ),
            ),

          // Bouton de retour
          Positioned(
            left: 15,
            top: 40,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.mediumGrey.withOpacity(0.2),
                      blurRadius: 2,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Icon(
                  TablerIcons.chevron_left,
                  size: 20,
                ),
              ),
            ),
          ),

          // BottomSheet
          DraggableScrollableSheet(
            initialChildSize: 0.43,
            minChildSize: 0.43,
            maxChildSize: 0.8,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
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
                            size: 'text4', fontWeight: "bold"),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return AppColors.linearGradient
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentPosition == null
                                    ? 'Chargement...'
                                    : _currentAddress,
                                style: AppTextStyles.body(size: 'text5'),
                              ),
                              Text(
                                'Position actuelle',
                                style: AppTextStyles.body(
                                    color: AppColors.mediumGrey),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 30,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                  context, AppRoutes.addpositionscreen);
                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              padding: EdgeInsets.zero,
                              shadowColor: Colors.transparent,
                              overlayColor: Colors.transparent,
                              backgroundColor: Colors.grey[200],
                              foregroundColor: Colors.black,
                            ),
                            child: Text('Modifier',
                                style: AppTextStyles.body(size: 'text7')),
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
                            size: 'text4', fontWeight: "bold"),
                      ),
                    ),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      childAspectRatio: 3.4,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      children: [
                        _buildOptionButton(TablerIcons.home, 'Maison'),
                        _buildOptionButton(TablerIcons.building, 'Appartement'),
                        _buildOptionButton(TablerIcons.devices_2, 'Bureau'),
                        _buildOptionButton(TablerIcons.books, 'Autre'),
                      ],
                    ),
                    selectedOption == null ? const SizedBox() : const Divider(),
                    if (selectedOption != null) ...[
                      const SizedBox(height: 16),
                      if (selectedOption == 'Maison' ||
                          selectedOption == 'Appartement' ||
                          selectedOption == 'Bureau') ...[
                        _buildTextField('Etage', etageController),
                        const SizedBox(height: 16),
                        _buildTextField(
                            'Numéro de porte', numeroPorteController),
                        const SizedBox(height: 16),
                      ],
                      if (selectedOption == 'Appartement' ||
                          selectedOption == 'Bureau') ...[
                        _buildTextField(
                            'Nom du bâtiment', nomBatimentController),
                        const SizedBox(height: 16),
                      ],
                      _buildTextField('Informations supplémentaires',
                          informationsSupplementairesController,
                          maxLines: 3),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      text: 'Enregistrer l\'adresse',
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Mettez à jour la méthode _buildOptionButton
  Widget _buildOptionButton(IconData icon, String label) {
    bool isSelected = selectedOption == label;
    return GestureDetector(
      onTap: () {
        setState(() {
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
}

class CustomMarker extends StatelessWidget {
  final LatLng markerPosition;
  final String address;

  const CustomMarker({
    required this.markerPosition,
    required this.address,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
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
                Text(
                  address,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: AppTextStyles.body(fontWeight: 'bold'),
                  textAlign: TextAlign.center,
                ),
                GradientText(
                  'Utiliser ce point',
                  style: AppTextStyles.body(size: 'text7'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
