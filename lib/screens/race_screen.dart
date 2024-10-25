import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class RaceScreen extends StatefulWidget {
  const RaceScreen({super.key});

  @override
  State<RaceScreen> createState() => _RaceScreenState();
}

class _RaceScreenState extends State<RaceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isSearching = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = Tween<double>(begin: 0.6, end: 1.2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutCubic,
      ),
    );
    _animationController.repeat(reverse: true);

    // Arrêter l'animation après 5 secondes et changer l'état
    Future.delayed(const Duration(seconds: 5), () {
      _animationController.stop();
      setState(() {
        _isSearching = false;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/map.png"),
                fit: BoxFit.contain,
              ),
            ),
          ),
          !_isSearching
              ? Positioned(
                  top: 300,
                  left: 0,
                  child: Image.asset("assets/images/routes.png"),
                )
              : Positioned(
                  top: 300,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _animation.value,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              height: 320,
                              width: 320,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.mediumGrey.withOpacity(0.2),
                                    spreadRadius: 10,
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 220,
                              width: 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.mediumGrey.withOpacity(0.4),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 155,
                              width: 155,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.mediumGrey.withOpacity(0.6),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 117,
                              width: 117,
                              decoration: BoxDecoration(
                                color: AppColors.mediumGrey,
                                border: Border.all(color: AppColors.white),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
          Positioned(
            bottom: 20, // Positionne le conteneur à 20 pixels du bas
            left: 15,
            right: 15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.mediumGrey.withOpacity(0.2),
                          blurRadius: 2,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Icon(
                      TablerIcons.chevron_left,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 239,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 1,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _isSearching
                      ? Center(
                          child: Text(
                            "Recherche d'un coursier en cours...",
                            style: AppTextStyles.body(),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Le coursier se dirige à l'endroit indiqué",
                                style: AppTextStyles.body(),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.lightGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "Le coursier vous appellera pour plus d'informations",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.body(size: "text7"),
                                ),
                              ),
                              SizedBox(
                                height: 30,
                                child: Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 20,
                                      backgroundImage: AssetImage(
                                          "assets/images/livreur.jpg"),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        GradientText(
                                          "Souleymane O",
                                          style: AppTextStyles.body(
                                              fontWeight: "bold"),
                                        ),
                                        Text(
                                          "Livreur • 0145425765",
                                          style: AppTextStyles.body(
                                              color: AppColors.mediumGrey),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            // Logique pour WhatsApp
                                          },
                                          child: Image.asset(
                                              'assets/images/whapic.png'),
                                        ),
                                        const SizedBox(width: 20),
                                        GestureDetector(
                                          onTap: () {
                                            // Logique pour appeler
                                          },
                                          child: Image.asset(
                                              'assets/images/callpic.png'),
                                        ),
                                        const SizedBox(width: 20),
                                        GestureDetector(
                                          onTap: () {
                                            // Logique pour message
                                          },
                                          child: Image.asset(
                                              'assets/images/mespic.png'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Détails de la livraison",
                                  style: AppTextStyles.body(),
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ShaderMask(
                                    shaderCallback: (bounds) {
                                      return AppColors.linearGradient
                                          .createShader(bounds);
                                    },
                                    child: const Icon(
                                      TablerIcons.receipt,
                                      color: Colors.red,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ...List.generate(
                                      4,
                                      (index) => Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 2),
                                            child: ShaderMask(
                                              shaderCallback: (bounds) {
                                                return AppColors.linearGradient
                                                    .createShader(bounds);
                                              },
                                              child: const CircleAvatar(
                                                radius: 3,
                                                backgroundColor: Colors.red,
                                              ),
                                            ),
                                          )),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    TablerIcons.package,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  ...List.generate(
                                      4,
                                      (index) => const Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 2),
                                            child: CircleAvatar(
                                              radius: 3,
                                              backgroundColor: Colors.grey,
                                            ),
                                          )),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.delivery_dining,
                                      color: Colors.grey),
                                  const SizedBox(width: 8),
                                  ...List.generate(
                                      4,
                                      (index) => const Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 2),
                                            child: CircleAvatar(
                                              radius: 3,
                                              backgroundColor: Colors.grey,
                                            ),
                                          )),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.check_circle_outline,
                                      color: Colors.grey),
                                ],
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Le coursier se dirige vers l'endroit dans 2 minutes",
                                  style: AppTextStyles.body(color: Colors.grey)
                                      .copyWith(fontStyle: FontStyle.italic),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
