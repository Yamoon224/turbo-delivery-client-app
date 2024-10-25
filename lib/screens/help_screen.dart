import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:turbodeliveryclient/widgets/primary_button.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final List<Map<String, dynamic>> rubrique = [
    // Correction de "rebrique" à "rubrique"
    {
      'title': 'Commencer',
      'icon': TablerIcons.bell,
      'color': const Color(0xFF1573FE),
    },
    {
      'title': 'Comment devenir coursier',
      'icon': TablerIcons.settings,
      'color': const Color(0xFF049C6B),
    },
    {
      'title': 'Comment payer',
      'icon': TablerIcons.coins,
      'color': const Color(0xFFDF1525),
    },
  ];

  List<bool> _isExpanded = [false, false, false]; // État initial

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aide'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            text: "FAQ",
                            onPressed: () {
                              Navigator.pushNamed(context, AppRoutes.faqscreen);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryButton(
                            text: "Le support",
                            onPressed: () {
                              Navigator.pushNamed(context, AppRoutes.faqscreen);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      leading: const Icon(
                        TablerIcons.brand_facebook_filled,
                        color: Colors.blue,
                      ),
                      title: Text(
                        "Facebook",
                        style: AppTextStyles.body(),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(
                        TablerIcons.brand_whatsapp,
                        color: Colors.green,
                      ),
                      title: Text("Whatsapp", style: AppTextStyles.body()),
                    ),
                    ListTile(
                      leading: const Icon(
                        TablerIcons.brand_instagram,
                      ),
                      title: Text(
                        "Instagram",
                        style: AppTextStyles.body(),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      width: double.infinity,
      height: 108,
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withOpacity(0.3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Rendez-vous sur le portail de Turbo Delivery',
            style: AppTextStyles.body(),
          ),
          const SizedBox(height: 8),
          GradientText(
            'www.turbodelivery.com',
            style: AppTextStyles.body(),
          ),
        ],
      ),
    );
  }
}
