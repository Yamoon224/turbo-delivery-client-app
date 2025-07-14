import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:turbodeliveryclient/widgets/primary_button.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/env_config.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../utils/dashed_line_painter.dart';

class RaceScreen extends StatefulWidget {
  const RaceScreen({super.key, this.hasOrder = false, this.orderItem});

  final Map<String, dynamic>? orderItem;
  final bool hasOrder;

  @override
  State<RaceScreen> createState() => _RaceScreenState();
}

class _RaceScreenState extends State<RaceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  bool _isSearching = false;
  //bool _isSearching = true;
  bool _isFirstStepCompleted = false;
  bool _isFullPathCompleted = false; // Nouvelle variable

  GoogleMapController? _mapController;
  final LatLng _center = const LatLng(5.3364, -4.0267); // Coordonnées d'Abidjan

  LatLng? _currentPosition;
  final Location _location = Location();

  LatLng? _dragPosition;
  Set<Marker> _markers = {};

  LatLng? _driverPosition;
  LatLng _deliveryDestination =
      const LatLng(5.3200, -4.0167); // Position de livraison finale
  Timer? _driverMovementTimer;
  late final WebSocketChannel _channel; // WebSocket channel
  StreamSubscription? _webSocketSubscription; // Subscription for messages

  Map<PolylineId, Polyline> polylines = {};
  List<LatLng> polylineCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();
  final String googleAPiKey = EnvConfig.mapsApiKey;

  // Environ 0.009 degrés = 1 km
  static const double ONE_KM = 0.009;

  Map<PolylineId, Polyline> deliveryPolylines = {};
  List<LatLng> deliveryPolylineCoordinates = [];

  BitmapDescriptor? _deliveryMarkerIcon;
  BitmapDescriptor? _userMarkerIcon;
  BitmapDescriptor? _packageMarkerIcon;

  int estimatedDurationInMinutes = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _createMarkerIcons();
    });
    // Initialiser l'AnimationController
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _animation =
        Tween<double>(begin: 0.8, end: 1.2).animate(_animationController);

    // Premier délai pour arrêter la recherche
    // Future.delayed(const Duration(seconds: 5), () {
    //   _animationController.stop();
    //   setState(() {
    //     _isSearching = false;
    //   });

    //   // Deuxième délai pour mettre à jour l'étape suivante
    //   Future.delayed(const Duration(seconds: 5), () {
    //     setState(() {
    //       _isFirstStepCompleted = true;
    //     });

    //     // Troisième délai pour compléter tout le parcours
    //     Future.delayed(const Duration(seconds: 5), () {
    //       setState(() {
    //         _isFullPathCompleted = true;
    //       });
    //       _showDeliveryCodeDialog(context); // Afficher le dialogue ici
    //     });
    //   });
    // });

    _getCurrentLocation().then((_) {
      if (_currentPosition != null) {
        setState(() {
          // Position du livreur à 1 km au nord de l'utilisateur
          _driverPosition = LatLng(
              _currentPosition!.latitude + ONE_KM, _currentPosition!.longitude);

          // Position de livraison à 1 km au sud de l'utilisateur
          _deliveryDestination = LatLng(
              _currentPosition!.latitude - ONE_KM, _currentPosition!.longitude);
        });
        _getPolylinePoints();
        _getDeliveryPolylinePoints();
      }
    });

    // Initialiser la position du livreur
    // _driverPosition =
    //     const LatLng(5.3464, -4.0367); // Position initiale du livreur
    _startDriverMovement();

    _createMarkerIcons();
    // Initialisez le WebSocket
    _channel = WebSocketChannel.connect(
      Uri.parse('ws://147.79.101.226:3001'),
    );
    print("loooooooooo12");

    // Abonnez-vous aux messages du WebSocket
    _webSocketSubscription = _channel.stream.listen(
      (message) {
        _handleWebSocketMessage(message);
      },
      onError: (error) {
        debugPrint('WebSocket error: $error');
      },
      onDone: () {
        debugPrint('WebSocket closed');
      },
    );
  }

  void _handleWebSocketMessage(dynamic message) {
    debugPrint('Message reçu: $message');
    setState(() {
      final parsedMessage = message as Map<String, dynamic>;
      final data = parsedMessage['data'] as Map<String, dynamic>;

      print("loooooooooo123");
      print(parsedMessage);

      _driverPosition = LatLng(
        double.parse(data['lat']),
        double.parse(data['long']),
      );
    });
  }

  @override
  void dispose() {
    _driverMovementTimer?.cancel();
    _mapController?.dispose();
    _animationController.dispose();
    _webSocketSubscription?.cancel();
    _channel.sink.close();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Vérifier les permissions
      bool serviceEnabled = await _location.serviceEnabled();

      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return;
      }

      PermissionStatus permissionGranted = await _location.hasPermission();

      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) return;
      }

      LocationData locationData = await _location.getLocation().timeout(
            const Duration(seconds: 10),
            onTimeout: () =>
                throw TimeoutException('Location request timed out'),
          );

      setState(() {
        _currentPosition = LatLng(
          locationData.latitude!,
          locationData.longitude!,
        );
      });
    } catch (e) {
      debugPrint("Erreur détaillée lors de l'obtention de la position: $e");
    }
  }

  void _startDriverMovement() {
    const updateInterval = Duration(seconds: 3);
    int currentPointIndex = 0;
    List<LatLng> currentSegmentPoints = [];
    List<LatLng> traveledPoints = []; // Points déjà parcourus

    _driverMovementTimer = Timer.periodic(updateInterval, (timer) async {
      if (_currentPosition != null && _driverPosition != null) {
        if (currentSegmentPoints.isEmpty) {
          if (!_isFirstStepCompleted) {
            currentSegmentPoints = await _getRouteCoordinates(
              _driverPosition!,
              _currentPosition!,
            );
          } else if (!_isFullPathCompleted) {
            currentSegmentPoints = await _getRouteCoordinates(
              _currentPosition!,
              _deliveryDestination,
            );
            currentPointIndex = 0;
          }
        }

        if (currentSegmentPoints.isNotEmpty &&
            currentPointIndex < currentSegmentPoints.length) {
          setState(() {
            _driverPosition = currentSegmentPoints[currentPointIndex];

            // Ajouter le point au trajet parcouru
            traveledPoints.add(currentSegmentPoints[currentPointIndex]);

            // Mettre à jour les polylines
            polylines.clear();
            // Polyline avec dégradé pour le trajet parcouru
            _addGradientPolyLine(traveledPoints, "traveled");
            // Polyline bleue pour le reste du trajet
            if (currentPointIndex < currentSegmentPoints.length - 1) {
              _addPolyLine(
                currentSegmentPoints.sublist(currentPointIndex),
                "remaining",
                Colors.grey.shade400,
              );
            }

            currentPointIndex++;

            // Vérifier si nous avons atteint la fin du segment
            if (currentPointIndex >= currentSegmentPoints.length) {
              if (!_isFirstStepCompleted) {
                _isFirstStepCompleted = true;
                currentSegmentPoints
                    .clear(); // Préparer pour le prochain segment
              } else if (!_isFullPathCompleted) {
                _isFullPathCompleted = true;
                timer.cancel();
                _showDeliveryCodeDialog(context);
              }
            }

            // Mettre à jour les marqueurs
            _updateMarkers();

            // Mettre à jour le temps estimé
            if (estimatedDurationInMinutes > 0) {
              estimatedDurationInMinutes =
                  ((currentSegmentPoints.length - currentPointIndex) * 3 / 60)
                      .round();
            }
          });
        }
      }
    });
  }

  Future<List<LatLng>> _getRouteCoordinates(
      LatLng origin, LatLng destination) async {
    List<LatLng> polylineCoordinates = [];

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(origin.latitude, origin.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
        optimizeWaypoints: true, // Optimiser le trajet
      ),
      googleApiKey: googleAPiKey,
    );

    if (result.points.isNotEmpty) {
      setState(() {
        estimatedDurationInMinutes = (result.totalDurationValue! / 60).round();
      });
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
    }

    return polylineCoordinates;
  }

  void _addPolyLine(List<LatLng> polylineCoordinates, String id, Color color) {
    PolylineId polylineId = PolylineId(id);
    Polyline polyline = Polyline(
      polylineId: polylineId,
      color: color,
      points: polylineCoordinates,
      width: 3,
    );
    polylines[polylineId] = polyline;
  }

  Future<void> _getPolylinePoints() async {
    if (_currentPosition == null || _driverPosition == null) return;

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin:
            PointLatLng(_driverPosition!.latitude, _driverPosition!.longitude),
        destination: PointLatLng(
            _currentPosition!.latitude, _currentPosition!.longitude),
        mode: TravelMode.driving,
        optimizeWaypoints: true,
      ),
      googleApiKey: googleAPiKey,
    );

    if (result.points.isNotEmpty) {
      int estimatedDurationInSeconds = result.totalDurationValue!;
      int estimatedDurationInMinutes =
          (estimatedDurationInSeconds / 60).round();
      polylineCoordinates = result.points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();
      setState(() {
        _addGradientPolyLine(polylineCoordinates, "poly1");
        // _addPolyLine(polylineCoordinates, "poly1", Colors.blue);
      });
    }
  }

  void _updateMarkers() {
    _markers = {
      if (_currentPosition != null)
        Marker(
          markerId: const MarkerId('user'),
          position: _currentPosition!,
          icon: _userMarkerIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      if (_driverPosition != null)
        Marker(
          markerId: const MarkerId('driver'),
          position: _driverPosition!,
          icon: _deliveryMarkerIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      Marker(
        markerId: const MarkerId('destination'),
        position: _deliveryDestination,
        icon: _packageMarkerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        anchor: const Offset(0.5, 0.5),
        zIndex: 2,
      ),
    };

    // Modification ici : récupérer le zoom actuel avant de mettre à jour la caméra
    if (_mapController != null && _driverPosition != null) {
      _mapController!.getZoomLevel().then((currentZoom) {
        _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: _driverPosition!,
              zoom:
                  currentZoom, // Utiliser le zoom actuel au lieu d'une valeur fixe
              // tilt: 80.0,
              // bearing: 0.0,
            ),
          ),
        );
      });
    }
  }

  Future<void> _getDeliveryPolylinePoints() async {
    if (_currentPosition == null) return;

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(
            _currentPosition!.latitude, _currentPosition!.longitude),
        destination: PointLatLng(
            _deliveryDestination.latitude, _deliveryDestination.longitude),
        mode: TravelMode.driving,
        optimizeWaypoints: true,
      ),
      googleApiKey: googleAPiKey,
    );

    if (result.points.isNotEmpty) {
      int estimatedDurationInSeconds = result.totalDurationValue!;
      int estimatedDurationInMinutes =
          (estimatedDurationInSeconds / 60).round();
      deliveryPolylineCoordinates = result.points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();
      setState(() {
        _addGradientPolyLine(deliveryPolylineCoordinates, "poly2");
      });
    }
  }

  void _addGradientPolyLine(List<LatLng> polylineCoordinates, String id) {
    int segments = polylineCoordinates.length - 1;

    for (int i = 0; i < segments; i++) {
      // Calculer la couleur pour ce segment
      double progress = i / segments;
      Color segmentColor = Color.lerp(
        AppColors.linearGradient.colors[0],
        AppColors.linearGradient.colors[1],
        progress,
      )!;

      PolylineId polylineId = PolylineId('${id}_$i');
      Polyline polyline = Polyline(
        polylineId: polylineId,
        color: segmentColor,
        points: [
          polylineCoordinates[i],
          polylineCoordinates[i + 1],
        ],
        width: 3,
      );

      polylines[polylineId] = polyline;
    }
  }

  Future<void> _createMarkerIcons() async {
    try {
      final BitmapDescriptor deliveryIcon = await BitmapDescriptor.asset(
        ImageConfiguration.empty,
        width: 30,
        height: 30,
        'assets/images/livreurbitmap.png',
      );
      final BitmapDescriptor userIcon = await BitmapDescriptor.asset(
        ImageConfiguration.empty,
        width: 30,
        height: 30,
        'assets/images/userbit.png',
      );
      final BitmapDescriptor packageIcon = await BitmapDescriptor.asset(
        ImageConfiguration.empty,
        width: 30,
        height: 30,
        'assets/images/packagebit.png',
      );

      setState(() {
        _deliveryMarkerIcon = deliveryIcon;
        _userMarkerIcon = userIcon;
        _packageMarkerIcon = packageIcon;
        // Forcer la mise à jour des marqueurs après avoir chargé l'icône
        _updateMarkers();
      });
    } catch (e) {
      debugPrint("Error creating marker icon: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition ??
                  _center, // Utilisez la position actuelle si disponible
              zoom: 15.0,
            ),
            onMapCreated: (GoogleMapController controller) {
              try {
                _mapController = controller;
                if (_currentPosition != null) {
                  controller.animateCamera(
                    CameraUpdate.newCameraPosition(
                      CameraPosition(
                        target: _driverPosition!,
                        zoom: 15.0,
                      ),
                    ),
                  );
                }
              } catch (e) {
                print("Error animating camera: $e");
              }
            },
            markers: _markers,
            onTap: (LatLng position) {
              setState(() {
                _dragPosition = position;
                _markers = {
                  Marker(
                    markerId: const MarkerId('dragMarker'),
                    position: position,
                    draggable: true,
                    onDragEnd: (newPosition) {
                      setState(() {
                        _dragPosition = newPosition;
                      });
                    },
                  ),
                };
              });
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true, // Activez le bouton de localisation
            zoomControlsEnabled: true, // Activez les contrôles de zoom
            mapToolbarEnabled: false,
            polylines: Set<Polyline>.of(polylines.values)
              ..addAll(deliveryPolylines.values),
          ),
          // if (!_isSearching && widget.hasOrder)
          //   Positioned(
          //     top: 200,
          //     left: 0,
          //     child: Image.asset("assets/images/routes1.png"),
          //   )
          // else if (_isSearching && !widget.hasOrder)
          //   Positioned(
          //     top: 300,
          //     left: 0,
          //     child: Image.asset("assets/images/routes.png"),
          //   )
          //  else
          if (_currentPosition == null)
            Positioned(
              top: 300,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _animation.value,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          height: 320,
                          width: 320,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mediumGrey.withOpacity(0.2),
                                spreadRadius: 10,
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 220,
                          width: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mediumGrey.withOpacity(0.4),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 155,
                          width: 155,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mediumGrey.withOpacity(0.6),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 117,
                          width: 117,
                          decoration: BoxDecoration(
                            color: AppColors.mediumGrey,
                            border: Border.all(color: AppColors.white),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          Positioned(
            bottom: 20,
            left: 15,
            right: 15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBackButton(),
                const SizedBox(height: 10),
                if (widget.hasOrder && !_isSearching) _buildOrderDetails(),
                const SizedBox(height: 10),
                _buildDeliveryStatus(),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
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
    );
  }

  void _handleCommunication(String type) {
    switch (type) {
      case 'whatsapp':
        // Logique pour WhatsApp
        break;
      case 'call':
        // Logique pour appeler
        break;
      case 'message':
        // Logique pour message
        break;
    }
  }

  Widget _buildOrderDetails() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  image: DecorationImage(
                    image: AssetImage(widget.orderItem!['imagePath']),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Votre commande",
                    style: AppTextStyles.body(size: "text7"),
                  ),
                  GradientText(
                    "Arrive dans 30 minutes",
                    style: AppTextStyles.body(fontWeight: "bold"),
                  ),
                  Row(
                    children: [
                      Text(
                        "Code de livraison ",
                        style: AppTextStyles.body(size: "text7"),
                      ),
                      GradientText(
                        "N3466",
                        style: AppTextStyles.body(fontWeight: "bold"),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const Divider(
            color: AppColors.lightGrey,
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Double fromage burger (2)...",
                    style: AppTextStyles.body(),
                  ),
                  Row(
                    children: [
                      GradientText(
                        "26 500 F CFA",
                        style: AppTextStyles.body(fontWeight: "bold"),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: AppColors.mediumGrey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        "2 articles",
                        style: AppTextStyles.body(
                            size: "text7", color: AppColors.mediumGrey),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: AppColors.mediumGrey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        "Paiement cash",
                        style: AppTextStyles.body(
                            size: "text7", color: AppColors.mediumGrey),
                      ),
                    ],
                  ),
                ],
              ),
              PrimaryButton(
                height: 30,
                text: "Détails",
                onPressed: () => _showOrderDetailsDialog(context),
              )
            ],
          ),
        ],
      ),
    );
  }

  void _showOrderDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Stack(
          children: [
            Dialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: SingleChildScrollView(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GradientText(
                        "Votre commande",
                        style: AppTextStyles.body(
                            fontWeight: "bold", size: "text4"),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Text(
                            "Vous avez 2 articles chez ",
                            style: AppTextStyles.body(),
                          ),
                          GradientText(
                            "Agha",
                            style: AppTextStyles.body(fontWeight: "bold"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildOrderItem(
                        "Double Burger au fromage",
                        "8 500 F CFA",
                        "assets/images/food1.png",
                      ),
                      const SizedBox(height: 10),
                      _buildOrderItem(
                        "Burger au poulet",
                        "8 500 F CFA",
                        "assets/images/food2.png",
                      ),
                      const Divider(height: 30, color: AppColors.lightGrey),
                      _buildPriceRow(
                          "Double fromage burger (2)", "17 000 F CFA"),
                      _buildPriceRow("Bangalore", "8 500 F CFA"),
                      _buildPriceRow("Frais de services", "1 500 F CFA"),
                      _buildPriceRow("Livraison", "1 000 F CFA"),
                      const SizedBox(height: 20),
                      _buildPriceRow("Total", "26 500 F CFA", isTotal: true),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        text: "Annuler la course",
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(
                              context, AppRoutes.cancelorderscreen);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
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
  }

  Widget _buildOrderItem(String title, String price, String imagePath) {
    return SizedBox(
      height: 60,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              imagePath,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body(),
                ),
                GradientText(
                  price,
                  style: AppTextStyles.body(fontWeight: "bold"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String price, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          isTotal
              ? GradientText(
                  label,
                  style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
                )
              : Text(
                  label,
                  style: AppTextStyles.body(
                    size: "text7",
                    fontWeight: "regular",
                  ),
                ),
          isTotal
              ? GradientText(
                  price,
                  style: AppTextStyles.body(fontWeight: "bold", size: "text5"),
                )
              : Text(
                  price,
                  style: AppTextStyles.body(size: "text7"),
                ),
        ],
      ),
    );
  }

  Widget _buildDeliveryStatus() {
    return Container(
      height: 239,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: _isSearching
          ? Center(
              child: Text(
                "Recherche d'un coursier en cours...",
                style: AppTextStyles.body(),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  widget.hasOrder
                      ? SizedBox(
                          height: 70,
                          child: Row(
                            children: [
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(
                                    TablerIcons.circle_filled,
                                    color: Colors.orange,
                                    size: 20,
                                  ),
                                  CustomPaint(
                                    painter: DashedLinePainter(
                                      color: AppColors.mediumGrey,
                                    ),
                                    size: const Size(2, 20),
                                  ),
                                  ShaderMask(
                                    shaderCallback: (bounds) {
                                      return AppColors.linearGradient
                                          .createShader(bounds);
                                    },
                                    child: const Icon(
                                        TablerIcons.map_pin_filled,
                                        color: Colors.red,
                                        size: 20),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Restaurant Agha - Marcory Zone 4",
                                        style: AppTextStyles.body(
                                            fontWeight: "bold"),
                                      ),
                                      Text(
                                        "Prise en charge • dans",
                                        style: AppTextStyles.body(
                                            color: AppColors.mediumGrey),
                                      ),
                                    ],
                                  ),
                                  // Container(
                                  //   height: 20,
                                  //   width: 1,
                                  //   color: AppColors.lightGrey,
                                  // ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Tour Ivoire - VGE",
                                        style: AppTextStyles.body(
                                            fontWeight: "bold"),
                                      ),
                                      Text(
                                        "Livraison • dans 30 minutes",
                                        style: AppTextStyles.body(
                                            color: AppColors.mediumGrey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            Text(
                              "Le coursier se dirige à l'endroit indiqué",
                              style: AppTextStyles.body(),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 12),
                              decoration: BoxDecoration(
                                color: AppColors.lightGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "Le coursier vous appellera pour plus d'informations",
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body(size: "text7"),
                              ),
                            ),
                          ],
                        ),
                  SizedBox(
                    height: 40,
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          backgroundImage:
                              AssetImage("assets/images/livreur.jpg"),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GradientText(
                              "Souleymane O",
                              style: AppTextStyles.body(fontWeight: "bold"),
                            ),
                            Text(
                              "Livreur 0145425765",
                              style: AppTextStyles.body(
                                  color: AppColors.mediumGrey),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _handleCommunication('whatsapp'),
                              child: Image.asset('assets/images/whapic.png'),
                            ),
                            const SizedBox(width: 20),
                            GestureDetector(
                              onTap: () => _handleCommunication('call'),
                              child: Image.asset('assets/images/callpic.png'),
                            ),
                            const SizedBox(width: 20),
                            GestureDetector(
                              onTap: () => _handleCommunication('message'),
                              child: Image.asset('assets/images/mespic.png'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Détails de la livraison",
                      style: AppTextStyles.body(),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) {
                          return AppColors.linearGradient.createShader(bounds);
                        },
                        child: const Icon(
                          TablerIcons.receipt,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ...List.generate(
                        4,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: ShaderMask(
                            shaderCallback: (bounds) {
                              return AppColors.linearGradient
                                  .createShader(bounds);
                            },
                            child: const CircleAvatar(
                              radius: 3,
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Icône du milieu (soup/package)
                      widget.hasOrder
                          ? ShaderMask(
                              shaderCallback: (bounds) {
                                return (_isFirstStepCompleted ||
                                        _isFullPathCompleted)
                                    ? AppColors.linearGradient
                                        .createShader(bounds)
                                    : const LinearGradient(
                                            colors: [Colors.grey, Colors.grey])
                                        .createShader(bounds);
                              },
                              child: const Icon(TablerIcons.soup,
                                  color: Colors.white),
                            )
                          : ShaderMask(
                              shaderCallback: (bounds) {
                                return (_isFirstStepCompleted ||
                                        _isFullPathCompleted)
                                    ? AppColors.linearGradient
                                        .createShader(bounds)
                                    : const LinearGradient(
                                            colors: [Colors.grey, Colors.grey])
                                        .createShader(bounds);
                              },
                              child: const Icon(TablerIcons.package,
                                  color: Colors.white),
                            ),
                      const SizedBox(width: 8),
                      // Points et icône de livraison
                      ...List.generate(
                        4,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: _isFullPathCompleted
                              ? ShaderMask(
                                  shaderCallback: (bounds) {
                                    return AppColors.linearGradient
                                        .createShader(bounds);
                                  },
                                  child: const CircleAvatar(
                                    radius: 3,
                                    backgroundColor: Colors.white,
                                  ),
                                )
                              : const CircleAvatar(
                                  radius: 3,
                                  backgroundColor: Colors.grey,
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _isFullPathCompleted
                          ? ShaderMask(
                              shaderCallback: (bounds) {
                                return AppColors.linearGradient
                                    .createShader(bounds);
                              },
                              child: const Icon(Icons.delivery_dining,
                                  color: Colors.white),
                            )
                          : const Icon(Icons.delivery_dining,
                              color: Colors.grey),
                      const SizedBox(width: 8),
                      // Derniers points et icône
                      ...List.generate(
                        4,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: _isFullPathCompleted
                              ? ShaderMask(
                                  shaderCallback: (bounds) {
                                    return AppColors.linearGradient
                                        .createShader(bounds);
                                  },
                                  child: const CircleAvatar(
                                    radius: 3,
                                    backgroundColor: Colors.white,
                                  ),
                                )
                              : const CircleAvatar(
                                  radius: 3,
                                  backgroundColor: Colors.grey,
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _isFullPathCompleted
                          ? ShaderMask(
                              shaderCallback: (bounds) {
                                return AppColors.linearGradient
                                    .createShader(bounds);
                              },
                              child: const Icon(Icons.check_circle_outline,
                                  color: Colors.white),
                            )
                          : const Icon(Icons.check_circle_outline,
                              color: Colors.grey),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.hasOrder
                          ? (_isFirstStepCompleted
                              ? "Le coursier est au resto et attend le colis"
                              : "Le coursier se dirige vers le restaurant dans 2 minutes")
                          : ((!_isFirstStepCompleted && !_isFullPathCompleted
                              ? "Le coursier se dirige vers l'endroit dans $estimatedDurationInMinutes minutes"
                              : _isFirstStepCompleted && !_isFullPathCompleted
                                  ? "Colis récupéré livraison en cours"
                                  : "Livraison terminée")),
                      style:
                          AppTextStyles.body(color: Colors.grey, size: "text7")
                              .copyWith(fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // Ajouter cette nouvelle méthode
  void _showDeliveryCodeDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GradientText(
                  "Vérification du code de livraison",
                  style: AppTextStyles.body(fontWeight: "bold", size: "text4"),
                ),
                const SizedBox(height: 20),
                Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      "Entrez le code de livraison que vous avez reçu en Inbox",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(size: "text7"),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 40,
                  child: TextField(
                    style: AppTextStyles.body(),
                    decoration: InputDecoration(
                      hintText: 'Code',
                      hintStyle: AppTextStyles.body(),
                      filled: true,
                      fillColor: AppColors.textFieldColor,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  text: "Valider",
                  onPressed: () {
                    Navigator.pop(context);
                    _showSuccessDialog(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 1,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    TablerIcons.check,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                GradientText(
                  "Félicitation",
                  style: AppTextStyles.title(fontWeight: "bold"),
                ),
                const SizedBox(height: 10),
                Text(
                  "Vous avez reçu votre colis",
                  style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
                ),
                const SizedBox(height: 10),
                Text(
                  "Nous espérons que vous avez apprécié le déroulement de cette opération",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(
                    size: "text7",
                    color: AppColors.mediumGrey,
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  text: "Noter la course",
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.ratescreen);
                    // Ajouter la navigation vers l'écran de notation
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
