import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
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
        title: const Text('FAQ'),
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
                    SizedBox(
                      height: 116,
                      child: ListView.builder(
                        itemCount: rubrique.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return _buildIconButton(
                            rubrique[index]['icon'] as IconData,
                            rubrique[index]['title'] as String,
                            rubrique[index]['color'] as Color,
                          );
                        },
                        shrinkWrap: true,
                        physics: const ClampingScrollPhysics(),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GradientText(
                          'Suggestions',
                          style: AppTextStyles.body(
                              fontWeight: "bold", size: "text4"),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            'Tous',
                            style: AppTextStyles.body(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildExpandableItem(
                      'Comment créer un compte ?',
                      'Ouvrez l\'application TURBO DELIVERY pour commencer et suivez les étapes',
                      isExpanded: _isExpanded[0],
                      index: 0,
                    ),
                    _buildExpandableItem(
                      'Comment ajouter un mode de paiement par cette application ?',
                      'Pour ajouter un mode de paiement, allez dans les paramètres de votre compte.',
                      isExpanded: _isExpanded[1],
                      index: 1,
                    ),
                    _buildExpandableItem(
                      'À quelle heure ouvre je dois recevoir mes commande ?',
                      'Les commandes sont généralement livrées dans un délai de 30 minutes.',
                      isExpanded: _isExpanded[2],
                      index: 2,
                    ),
                    const SizedBox(height: 20),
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

  Widget _buildIconButton(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(right: 16),
      height: 116,
      width: 144,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Icon(icon, size: 24, color: color),
          Text(
            label,
            style: AppTextStyles.body(fontWeight: "bold"),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableItem(String title, String content,
      {required bool isExpanded, required int index}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.lightGrey),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Align(
            alignment: Alignment.centerLeft,
            child: GradientText(
              title,
              textAlign: TextAlign.left,
              style: AppTextStyles.body(fontWeight: "bold", size: "text5"),
            ),
          ),
          trailing: Icon(
            _isExpanded[index] ? TablerIcons.minus : TablerIcons.plus,
            color: Colors.red,
            size: 20,
          ),
          initiallyExpanded: isExpanded,
          onExpansionChanged: (bool expanded) {
            setState(() {
              _isExpanded[index] = expanded;
            });
          },
          childrenPadding: const EdgeInsets.all(16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              content,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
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
