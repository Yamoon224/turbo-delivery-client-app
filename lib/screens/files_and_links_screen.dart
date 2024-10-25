import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:turbodeliveryclient/utils/app_text_styles.dart';

import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class FilesAndLinksScreen extends StatelessWidget {
  const FilesAndLinksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Simulons la présence de fichiers pour l'exemple
    final List<String> files = [
      'bag.jpg',
      'bag1.png',
      'shoes.jpg',
      'chaussure.png'
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fichiers et liens'),
      ),
      body: files.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 82,
                    width: 82,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.linearGradient,
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.primaryRed.withOpacity(0.4),
                              offset: const Offset(0, 2),
                              blurRadius: 10,
                              spreadRadius: 3)
                        ]),
                    child: const Icon(TablerIcons.x,
                        size: 32, color: AppColors.white),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Il y a aucun fichier média dans cette conversation',
                    style: AppTextStyles.body(),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientText(
                    "Aujourd'hui",
                    style:
                        AppTextStyles.body(size: "text4", fontWeight: "bold"),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: files.length,
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            'assets/images/${files[index]}',
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
