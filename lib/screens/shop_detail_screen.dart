import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class ShopDetailScreen extends StatefulWidget {
  final String shopName;
  final String shopImage;
  const ShopDetailScreen(
      {super.key, required this.shopName, required this.shopImage});

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Informations"),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              height: 92,
              width: 92,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                image: DecorationImage(
                    image: AssetImage(widget.shopImage), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 10),
            GradientText(widget.shopName,
                style: AppTextStyles.body(size: "text4", fontWeight: "bold")),

            const SizedBox(height: 40),

            // Liste des options
            ListTile(
              leading: const Icon(TablerIcons.trash),
              title: Text('Supprimer les message', style: AppTextStyles.body()),
            ),
            ListTile(
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.filesandlinksscreen);
              },
              leading: const Icon(TablerIcons.link),
              title: Text('Fichiers et liens', style: AppTextStyles.body()),
            ),
            ListTile(
              leading: const Icon(TablerIcons.search),
              title: Text('Rechercher dans la conversation',
                  style: AppTextStyles.body()),
            ),
            ListTile(
              onTap: () {
                showDialog(
                    context: context,
                    builder: (context) => Dialog(
                          insetPadding: const EdgeInsets.all(16),
                          child: Container(
                            height: 163,
                            width: MediaQuery.of(context).size.width,
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: [
                                GradientText('Pourquoi signaler',
                                    style:
                                        AppTextStyles.body(fontWeight: "bold")),
                                const SizedBox(height: 16),
                                ListTile(
                                  minTileHeight: 50,
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  title: Text('Contenu indésirable',
                                      style: AppTextStyles.body()),
                                ),
                                ListTile(
                                  minTileHeight: 50,
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  title:
                                      Text('Spam', style: AppTextStyles.body()),
                                )
                              ],
                            ),
                          ),
                        ));
              },
              leading:
                  const Icon(TablerIcons.flag, color: AppColors.primaryRed),
              title: Text('Signaler',
                  style: AppTextStyles.body(color: AppColors.primaryRed)),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Pour les Grands Hommes d\'Aujourd\'hui et de Demain\nMagasin de vêtements à Abidjan\nAngré, Abidjan',
                textAlign: TextAlign.center,
                style: AppTextStyles.body(color: AppColors.mediumGrey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
