import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late Locale _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage =
        Provider.of<LanguageProvider>(context, listen: false).currentLocale;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Langue'),
      ),
      body: ListView(
        children: [
          // Liste des langues disponibles
          _buildLanguageOption('Français', const Locale('fr', '')),
          _buildLanguageOption('English', const Locale('en', '')),
          _buildLanguageOption('Español', const Locale('es', '')),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(String language, Locale locale) {
    return ListTile(
      title: _selectedLanguage == locale
          ? GradientText(
              language,
              textAlign: TextAlign.left,
              style: AppTextStyles.body(),
            )
          : Text(
              language,
              style: AppTextStyles.body(),
            ),
      trailing: _selectedLanguage == locale
          ? ShaderMask(
              shaderCallback: (Rect bounds) {
                return AppColors.linearGradient.createShader(bounds);
              },
              child: const Icon(TablerIcons.check, color: Colors.red))
          : null,
      splashColor: Colors.transparent,
      onTap: () {
        setState(() {
          _selectedLanguage = locale;
          Provider.of<LanguageProvider>(context, listen: false)
              .changeLocale(locale);
        });
      },
    );
  }
}
