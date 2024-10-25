import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class FindLocationScreen extends StatefulWidget {
  const FindLocationScreen({super.key});

  @override
  State<FindLocationScreen> createState() => _FindLocationScreenState();
}

class _FindLocationScreenState extends State<FindLocationScreen> {
  final TextEditingController searchController = TextEditingController();
  bool isSearching = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextFormField(
          controller: searchController,
          onChanged: (value) {
            setState(() {
              isSearching = value.isNotEmpty;
            });
          },
          style: AppTextStyles.body(),
          decoration: InputDecoration(
            hintText: "Chercher par une ville, une rue, un quartier",
            filled: true,
            fillColor: AppColors.white,
            hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
            prefixIcon: const Icon(TablerIcons.search, size: 25),
            suffixIcon: isSearching
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        searchController.clear();
                        isSearching = false;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        height: 16,
                        width: 16,
                        decoration: const BoxDecoration(
                          color: AppColors.mediumGrey,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(TablerIcons.x,
                              size: 13, color: AppColors.white),
                        ),
                      ),
                    ),
                  )
                : null,
            border: _buildInputBorder(),
            enabledBorder: _buildInputBorder(),
            focusedBorder: _buildInputBorder(),
            disabledBorder: _buildInputBorder(),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    "Si vous ne trouvez pas votre adresse",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(size: "text7"),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Rendez-vous sur la ",
                        style: AppTextStyles.body(size: "text7"),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context,
                              AppRoutes.adddestinationinformationscreen);
                        },
                        child: GradientText(
                          "Carte",
                          style: AppTextStyles.body(size: "text7"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _buildInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: AppColors.lightGrey),
    );
  }
}
