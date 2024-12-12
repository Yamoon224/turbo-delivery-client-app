import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../routes/app_routes.dart';
import '../services/storage_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/constants.dart';
import '../utils/get_file_path.dart';
import 'gradient_text.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

class SettingsContainer extends StatefulWidget {
  const SettingsContainer({super.key});

  @override
  State<SettingsContainer> createState() => _SettingsContainerState();
}

class _SettingsContainerState extends State<SettingsContainer>
    with SingleTickerProviderStateMixin {
  late final StorageService _storageService;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _storageService = StorageService();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _controller.forward();
  }

  Future<void> _handleLogout() async {
    await _storageService.deleteToken();
    await _storageService.deleteRefreshToken();

    Navigator.of(context).pop();
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.signin,
      (route) => false,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GradientText("Paramètres", style: AppTextStyles.title()),
          const SizedBox(height: 20),
          _buildUserInfo(),
          const SizedBox(height: 30),
          _buildSettingsOption(TablerIcons.user, "Compte", context),
          _buildSettingsOption(TablerIcons.bell, "Notifications", context),
          _buildSettingsOption(TablerIcons.language, "Langue", context),
          _buildSettingsOption(TablerIcons.help_square, "Aide", context),
          _buildSettingsOption(
              TablerIcons.file_text, "Politique de confidentialité", context),
          _buildSettingsOption(TablerIcons.logout_2, "Déconnexion", context),
        ],
      ),
    );
  }

  Widget _buildUserInfo() {
    UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: true);

    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      // height: 124,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 80,
            width: 80,
            child: CircleAvatar(
              backgroundColor: AppColors.lightGrey,
              backgroundImage: userProvider.user?.avatarUrl != null
                  ? NetworkImage(
                      getFilePathCustomer(userProvider.user?.avatarUrl ?? ''),
                    )
                  : null,
              child: userProvider.user?.avatarUrl == null
                  ? const Icon(TablerIcons.user, size: 30)
                  : null,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "${userProvider.user?.nom} ${userProvider.user?.prenoms}" ?? '',
            style: AppTextStyles.body(fontWeight: "bold", size: "text4"),
          ),
          const SizedBox(height: 10),
          Text(
            userProvider.user?.email ?? '',
            style: AppTextStyles.body(),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsOption(
      IconData icon, String title, BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Logique de redirection selon le titre
        switch (title) {
          case "Compte":
            Navigator.pushNamed(context, AppRoutes.accountscreen);
            break;
          case "Notifications":
            Navigator.pushNamed(context, AppRoutes.notificationsscreen);
            break;
          case "Langue":
            Navigator.pushNamed(context, AppRoutes.languagescreen);
            break;
          case "Aide":
            Navigator.pushNamed(context, AppRoutes.helpscreen);
            break;
          case "Politique de confidentialité":
            Navigator.pushNamed(context, AppRoutes.politicsscreen);
            break;
          case "Déconnexion":
            _showCallRestaurantDialog();
            // Logique de déconnexion
            break;
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: SizedBox(
          height: 40,
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (Rect bounds) {
                  return AppColors.linearGradient.createShader(bounds);
                },
                child: Icon(icon, color: Colors.red),
              ),
              const SizedBox(width: 10),
              Text(title, style: AppTextStyles.body()),
            ],
          ),
        ),
      ),
    );
  }

  void _showCallRestaurantDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    gradient: AppColors.linearGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryRed.withOpacity(0.5),
                        blurRadius: 5,
                        spreadRadius: 10,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      TablerIcons.logout_2,
                      color: AppColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Etes vous sûre de vous déconnecter',
                  style: AppTextStyles.body(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        text: 'Annuler',
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PrimaryButton(
                        text: 'Continuer ',
                        onPressed: () {
                          _handleLogout();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
