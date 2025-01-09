import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import '../api/api_client.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/settings_container.dart';
import 'favoris_screen.dart';
import 'home_container.dart';
import 'messages_container.dart';
import 'orders_container.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  UserModel? user;

  final _storageService = StorageService();
  final apiService = ApiService(UserRepository(ApiClient()));
  String _currentAddress = 'Chargement...';
  bool _isLoading = true;

  void updateSelectedIndex(int index) {
    setState(() {
      _selectedIndex = index;
    });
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

  Future<void> _handleLogout() async {
    // Suppression des tokens

    final token = await _storageService.getToken();

    await _storageService.deleteToken();
    await _storageService.deleteRefreshToken();

    // Fermeture du drawer et redirection vers la page de login
    Navigator.of(context).pop(); // Ferme le drawer
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.signin, // Remplacez par votre route de login
      (route) => false,
    );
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
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _checkToken();
      await getUserInfo();

      // Vérifier si l'utilisateur est nul après getUserInfo
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      if (userProvider.user == null && mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.signin);
        return;
      }

      setState(() {
        _isLoading = false;
      });

      await _getCurrentLocation();
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.signin);
      }
      setState(() {
        _isLoading = false;
      });
      debugPrint('Erreur lors de l\'initialisation: $e');
    }
  }

  Future<void> getUserInfo() async {
    await apiService.getUserProfile();
  }

  Future<void> _checkToken() async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.signin);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: true);

    return Scaffold(
      drawer: _buildDrawer(),
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Container(
              decoration: BoxDecoration(
                gradient: _selectedIndex == 0 ? AppColors.linearGradient : null,
              ),
              child: _buildAppBar())),
      body: Builder(
        builder: (context) {
          switch (_selectedIndex) {
            case 0:
              return HomeContainer(isLoading: _isLoading);
            case 1:
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: FavorisScreen(),
              );
            case 2:
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: OrdersContainer(),
              );
            case 3:
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: MessagesContainer(
                  onUpdateIndex: updateSelectedIndex,
                  currentIndex: _selectedIndex,
                ),
              );
            case 4:
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: SettingsContainer(),
              );
            default:
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HomeContainer(isLoading: _isLoading),
              );
          }
        },
      ),
    );
  }

  AppBar _buildAppBar() {
    UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: true);
    if (_isLoading) {
      return AppBar(
        title: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 120,
                height: 15,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 180,
                height: 15,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ),
        leading: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Padding(
            padding: const EdgeInsets.only(left: 15),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      );
    }

    return AppBar(
      title: _selectedIndex != 0
          ? const SizedBox.shrink()
          : GestureDetector(
              onTap: () async {
                var result = await Navigator.pushNamed(
                    context, AppRoutes.findlocationscreen) as Map;

                setState(() {
                  _currentAddress = result['description'];
                });
              },
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DefaultTextStyle(
                        style: AppTextStyles.body(
                            size: "text4",
                            color: AppColors.white,
                            fontWeight: "bold"),
                        child: Text(
                          'Bonjour, ${userProvider.user?.prenoms}',
                        ),
                      ),
                      const SizedBox(height: 4), // Ajout d'un espace vertical
                      Row(
                        children: [
                          const Icon(TablerIcons.map_pin_filled,
                              color: Colors.white, size: 16),
                          const SizedBox(width: 4),
                          Expanded(
                            child: DefaultTextStyle(
                              style: AppTextStyles.body(
                                  size: "text5", color: AppColors.white),
                              child: Text(_currentAddress,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ),
                          const Icon(TablerIcons.chevron_down,
                              color: Colors.white, size: 16),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
      leading: Builder(
        builder: (BuildContext context) {
          String? avatarUrl = userProvider.user?.avatarUrl != null
              ? getFilePathCustomer(userProvider.user?.avatarUrl ?? '')
              : null;
          return GestureDetector(
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 15),
              child: CircleAvatar(
                backgroundImage:
                    avatarUrl == null ? null : NetworkImage(avatarUrl),
                child: avatarUrl == null
                    ? const Icon(TablerIcons.user, size: 30)
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      width: MediaQuery.of(context).size.width * 0.6,
      child: Padding(
        padding: const EdgeInsets.only(top: 60, bottom: 10),
        child: Column(
          children: [
            _buildDrawerHeader(),
            const SizedBox(height: 20),
            Expanded(child: _buildDrawerItems()),
            _buildDrawerItem(5, TablerIcons.mail, 'Nous contacter',
                isContact: true),
            _buildDrawerItem(6, TablerIcons.logout, 'Se déconnecter',
                isLogout: true),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader() {
    UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: true);
    String? avatarUrl = userProvider.user?.avatarUrl != null
        ? getFilePathCustomer(userProvider.user?.avatarUrl ?? '')
        : null;
    return Container(
      height: 45,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.4),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 0),
          ),
        ],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundImage: avatarUrl == null ? null : NetworkImage(avatarUrl),
            child: avatarUrl == null
                ? const Icon(TablerIcons.user, size: 30)
                : null,
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(userProvider.user?.nom ?? '', style: AppTextStyles.body()),
              Text(userProvider.user?.email ?? '',
                  style: AppTextStyles.body(size: "text7")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItems() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildDrawerItem(0, TablerIcons.home, 'Accueil'),
        _buildDrawerItem(1, TablerIcons.heart, 'Mes favoris'),
        _buildDrawerItem(2, TablerIcons.checkup_list, 'Mes commandes'),
        _buildDrawerItem(3, TablerIcons.message, 'Mes Messages'),
        _buildDrawerItem(4, TablerIcons.settings, 'Paramètres'),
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
            _handleLogout();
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
}
