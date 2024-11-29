import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../routes/app_routes.dart';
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  UserModel? user;
  final _storageService = StorageService();
  String _currentAddress = 'Chargement...';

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

  void getUserInfo() async {
    user = Provider.of<UserProvider>(context, listen: false).user;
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
        _currentAddress = 'Impossible d\'obtenir la localisation';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _checkToken();
    getUserInfo();
    _getCurrentLocation();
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
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Builder(
          builder: (context) {
            switch (_selectedIndex) {
              case 0:
                return const HomeContainer();
              case 1:
                return const FavorisScreen();
              case 2:
                return const OrdersContainer();
              case 3:
                return MessagesContainer(
                  onUpdateIndex: updateSelectedIndex,
                  currentIndex: _selectedIndex,
                );
              case 4:
                return const SettingsContainer();
              default:
                return const HomeContainer();
            }
          },
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: _selectedIndex != 0
          ? const SizedBox.shrink()
          : GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.findlocationscreen);
              },
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bonjour, ${user?.nom}',
                          style: AppTextStyles.body(size: "text4")),
                      const SizedBox(height: 4), // Ajout d'un espace vertical
                      Row(
                        children: [
                          const Icon(TablerIcons.map_pin_filled,
                              color: Colors.black, size: 16),
                          const SizedBox(width: 4),
                          Expanded(
                            child: DefaultTextStyle(
                              style: AppTextStyles.body(size: "text5"),
                              child: Text(_currentAddress,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ),
                          const Icon(TablerIcons.chevron_down,
                              color: Colors.black, size: 16),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
      leading: Builder(
        builder: (BuildContext context) {
          // String? avatarUrl = user?.avatarUrl != null
          //     ? getFilePath(user?.avatarUrl ?? '')
          //     : null;
          return GestureDetector(
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
            child: const Padding(
              padding: EdgeInsets.only(left: 15),
              child: CircleAvatar(
                  backgroundImage:
                      //avatarUrl == null
                      // ?
                      AssetImage('assets/images/profil.jpeg')
                  // : NetworkImage(avatarUrl),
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
          const CircleAvatar(
            backgroundImage: AssetImage('assets/images/profil.jpeg'),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sandrine Assi', style: AppTextStyles.body()),
              Text('sadekbranding@gmail.com',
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
