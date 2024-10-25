import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';
import '../widgets/gradient_switch.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool notificationsOutsideApp = false;
  bool popUpNotifications = false;
  bool newFeaturesNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSwitchListTile(
              'J’accepte de recevoir les notifications en dehors de l’appli',
              notificationsOutsideApp,
              (value) => setState(() => notificationsOutsideApp = value),
            ),
            _buildSwitchListTile(
              'J’autorise les notifications Pop-ups',
              popUpNotifications,
              (value) => setState(() => popUpNotifications = value),
            ),
            _buildSwitchListTile(
              'Recevoir les notifications des nouvelles fonctionnalités',
              newFeaturesNotifications,
              (value) => setState(() => newFeaturesNotifications = value),
            ),
            _buildSwitchListTile(
              'Promotions',
              notificationsOutsideApp,
              (value) => setState(() => notificationsOutsideApp = value),
            ),
            _buildSwitchListTile(
              'Courses récommandées',
              popUpNotifications,
              (value) => setState(() => popUpNotifications = value),
            ),
            _buildSwitchListTile(
              'Offres des partenaires',
              newFeaturesNotifications,
              (value) => setState(() => newFeaturesNotifications = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchListTile(
      String title, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.body(),
            ),
          ),
          const SizedBox(width: 80),
          const GradientSwitch(),
        ],
      ),
    );
  }
}
