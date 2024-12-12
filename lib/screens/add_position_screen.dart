import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../models/address_model.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../repositories/user_repository.dart';
import '../api/api_client.dart';
import '../widgets/custom_loading_overlay.dart';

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
  List addresses = [];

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
  AddressModel? recipientAddress;

  // Ajout d'une variable pour suivre si une adresse a été enregistrée
  bool isAddressRegistered = false;
  bool _isLoading = false;
  bool _isInitializing = true; // Nouvelle variable pour suivre l'initialisation

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      await Future.wait([
        getAddressEnums(),
        getAddresses(),
        _getCurrentLocation(),
      ]);

      if (addresses.isNotEmpty && mounted) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            _showBottomSheet();
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  Future<void> getAddressEnums() async {
    final response = await _apiService.getAddressEnums();
    setState(() {
      addressEnums = response;
    });
  }

  Future<void> getAddresses() async {
    final response = await _apiService.getAddresses();
    setState(() {
      addresses = response;
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (mounted) {
        setState(() {
          currentPosition = position;
          // Mettre à jour la caméra avec un zoom plus approprié
          if (mapController != null) {
            mapController!.animateCamera(
              CameraUpdate.newLatLngZoom(
                LatLng(position.latitude, position.longitude),
                15.0, // Réduire le zoom pour une meilleure vue d'ensemble
              ),
            );
          }
        });
      }

      // Mettre à jour l'adresse avec la position actuelle
      await _updateAddress(LatLng(position.latitude, position.longitude));
    } catch (e) {
      if (mounted) {
        setState(() {
          addressText = "Impossible d'obtenir la position";
        });
      }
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
    // Si currentPosition est null, on considère que c'est toujours en cours d'initialisation
    // if (currentPosition == null) {
    //   return const Scaffold(
    //     body: Center(
    //       child: CustomLoadingOverlay(),
    //     ),
    //   );
    // }

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Définir la position'),
          ),
          body: Stack(
            children: [
              GoogleMap(
                myLocationEnabled: true,
                mapToolbarEnabled: false,
                initialCameraPosition: CameraPosition(
                  target: currentPosition == null
                      ? _center
                      : LatLng(currentPosition!.latitude,
                          currentPosition!.longitude),
                  zoom: 18.0,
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
                      (bounds.northeast.latitude + bounds.southwest.latitude) /
                          2,
                      (bounds.northeast.longitude +
                              bounds.southwest.longitude) /
                          2,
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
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
                          style:
                              AppTextStyles.body(color: AppColors.mediumGrey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                top: MediaQuery.of(context).size.height / 2 - 76,
                child: Center(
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
                      if (!isDragging)
                        GestureDetector(
                          onTap: () {
                            _showBottomSheet();
                          },
                          child: Container(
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
                                      style: AppTextStyles.body(
                                          fontWeight: 'bold'),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                                GradientText(
                                  'Utiliser ce point',
                                  style: AppTextStyles.body(size: 'text7'),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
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
                        print(addressText);
                        Navigator.of(context).pop(recipientAddress);
                        // {
                        //   'type': widget.typePosition,
                        //   'position': addressText,
                        //   'latitude': currentPosition?.latitude,
                        //   'longitude': currentPosition?.longitude,
                        // }
                      },
                      text: 'Continuer',
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_isInitializing || _isLoading)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.black.withOpacity(0.5),
              ),
              child: const Center(
                child: CustomLoadingOverlay(),
              ),
            ),
          ),
      ],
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
    bool isAddressTypeExists =
        addresses.any((address) => address.libelle == label);

    return GestureDetector(
      onTap: () {
        setModalState(() {
          selectedOption = label;
        });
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
          crossAxisAlignment: CrossAxisAlignment.center,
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
            if (isAddressTypeExists)
              Icon(
                TablerIcons.check,
                size: 16,
                color: isSelected ? Colors.white : AppColors.primaryRed,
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

  // Nouvelle méthode pour afficher le bottomSheet
  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return _buildBottomSheetContent(setModalState);
        },
      ),
    );
  }

  Widget _buildBottomSheetContent(StateSetter setModalState) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildHeader(),
                  _buildCurrentLocation(),
                  _buildLocationTypeSection(setModalState),
                  if (selectedOption != null) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    _buildAddressForm(setModalState),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: GradientText(
            'Où devons nous livrer',
            style: AppTextStyles.body(size: 'text4', fontWeight: "bold"),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCurrentLocation() {
    return Row(
      children: [
        ShaderMask(
          shaderCallback: (Rect bounds) {
            return AppColors.linearGradient.createShader(bounds);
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
                addressText,
                style: AppTextStyles.body(size: 'text5'),
              ),
              Text(
                'Position actuelle',
                style: AppTextStyles.body(color: AppColors.mediumGrey),
              ),
            ],
          ),
        ),
        _buildModifyButton(),
      ],
    );
  }

  Widget _buildModifyButton() {
    return SizedBox(
      height: 30,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: EdgeInsets.zero,
          shadowColor: Colors.transparent,
          overlayColor: Colors.transparent,
          backgroundColor: Colors.grey[200],
          foregroundColor: Colors.black,
        ),
        child: Text('Modifier', style: AppTextStyles.body(size: 'text7')),
      ),
    );
  }

  Widget _buildLocationTypeSection(StateSetter setModalState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        GradientText(
          "Précisez l'endroit",
          style: AppTextStyles.body(size: 'text4', fontWeight: "bold"),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          childAspectRatio: 3.4,
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: addressEnums
              .map((type) => _buildOptionButton(
                    _getIconForType(type),
                    type,
                    setModalState,
                  ))
              .toList(),
        ),
      ],
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'Maison':
        return TablerIcons.home;
      case 'Appartement':
        return TablerIcons.building;
      case 'Bureau':
        return TablerIcons.devices_2;
      case 'École':
        return TablerIcons.books;
      default:
        return TablerIcons.home;
    }
  }

  Widget _buildAddressForm(StateSetter setModalState) {
    bool isExistingAddress =
        addresses.any((address) => address.libelle == selectedOption);

    if (isExistingAddress) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.textFieldColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Adresse existante',
                  style: AppTextStyles.body(fontWeight: 'bold'),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vous avez déjà enregistré une adresse de ce type.',
                  style: AppTextStyles.body(color: AppColors.mediumGrey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            text: 'Continuer',
            onPressed: () {
              final existingAddress = addresses.firstWhere(
                (address) => address.libelle == selectedOption,
              );
              existingAddress.position = addressText;
              Navigator.pop(context);
              Navigator.of(context).pop(existingAddress);
            },
          ),
        ],
      );
    }

    return Column(
      children: [
        if (selectedOption == 'Maison' ||
            selectedOption == 'Appartement' ||
            selectedOption == 'Bureau') ...[
          _buildTextField('Etage', etageController),
          const SizedBox(height: 16),
          _buildTextField('Numéro de porte', numeroPorteController),
          const SizedBox(height: 16),
        ],
        if (selectedOption == 'Appartement' || selectedOption == 'Bureau') ...[
          _buildTextField('Nom du bâtiment', nomBatimentController),
          const SizedBox(height: 16),
        ],
        _buildTextField(
          'Informations supplémentaires',
          informationsSupplementairesController,
          maxLines: 3,
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          text: 'Enregistrer l\'adresse',
          onPressed: () => _handleAddressRegistration(),
        ),
      ],
    );
  }

  Future<void> _handleAddressRegistration() async {
    if (!_validateFields()) return;

    setState(() => _isLoading = true);

    try {
      recipientAddress = await _apiService.addAddress(AddressModel(
        libelle: selectedOption!,
        etage: etageController.text,
        numeroPorte: numeroPorteController.text,
        batName: nomBatimentController.text,
        infoSupl: informationsSupplementairesController.text,
      ));
      recipientAddress!.position = addressText;

      setState(() {
        isAddressRegistered = true;
      });
      Navigator.pop(context);
    } catch (e) {
      _showErrorSnackBar('Erreur lors de l\'enregistrement de l\'adresse');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  bool _validateFields() {
    if (selectedOption == null) {
      _showErrorSnackBar('Veuillez sélectionner un type d\'endroit');
      return false;
    }

    if ((selectedOption == 'Maison' ||
            selectedOption == 'Appartement' ||
            selectedOption == 'Bureau') &&
        (etageController.text.isEmpty || numeroPorteController.text.isEmpty)) {
      _showErrorSnackBar('Veuillez renseigner l\'étage et le numéro de porte');
      return false;
    }

    if ((selectedOption == 'Appartement' || selectedOption == 'Bureau') &&
        nomBatimentController.text.isEmpty) {
      _showErrorSnackBar('Veuillez renseigner le nom du bâtiment');
      return false;
    }

    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
