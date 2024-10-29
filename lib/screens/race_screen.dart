import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:turbodeliveryclient/widgets/primary_button.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../utils/dashed_line_painter.dart';

class RaceScreen extends StatefulWidget {
  const RaceScreen({super.key, this.hasOrder = false, this.orderItem});

  final Map<String, dynamic>? orderItem;
  final bool hasOrder;

  @override
  State<RaceScreen> createState() => _RaceScreenState();
}

class _RaceScreenState extends State<RaceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isSearching = true;
  bool _isFirstStepCompleted = false;
  bool _isFullPathCompleted = false; // Nouvelle variable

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

    // Premier délai pour arrêter la recherche
    Future.delayed(const Duration(seconds: 5), () {
      _animationController.stop();
      setState(() {
        _isSearching = false;
      });

      // Deuxième délai pour mettre à jour l'étape suivante
      Future.delayed(const Duration(seconds: 5), () {
        setState(() {
          _isFirstStepCompleted = true;
        });

        // Troisième délai pour compléter tout le parcours
        Future.delayed(const Duration(seconds: 5), () {
          setState(() {
            _isFullPathCompleted = true;
          });
          _showDeliveryCodeDialog(context); // Afficher le dialogue ici
        });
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
          if (!_isSearching && widget.hasOrder)
            Positioned(
              top: 200,
              left: 0,
              child: Image.asset("assets/images/routes1.png"),
            )
          else if (_isSearching && !widget.hasOrder)
            Positioned(
              top: 300,
              left: 0,
              child: Image.asset("assets/images/routes.png"),
            )
          else
            Positioned(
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
                                color: AppColors.mediumGrey.withOpacity(0.2),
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
                                color: AppColors.mediumGrey.withOpacity(0.4),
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
                                color: AppColors.mediumGrey.withOpacity(0.6),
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
            bottom: 20,
            left: 15,
            right: 15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBackButton(),
                const SizedBox(height: 10),
                if (widget.hasOrder && !_isSearching) _buildOrderDetails(),
                const SizedBox(height: 10),
                _buildDeliveryStatus(),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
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
    );
  }

  void _handleCommunication(String type) {
    switch (type) {
      case 'whatsapp':
        // Logique pour WhatsApp
        break;
      case 'call':
        // Logique pour appeler
        break;
      case 'message':
        // Logique pour message
        break;
    }
  }

  Widget _buildOrderDetails() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  image: DecorationImage(
                    image: AssetImage(widget.orderItem!['imagePath']),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Votre commande",
                    style: AppTextStyles.body(size: "text7"),
                  ),
                  GradientText(
                    "Arrive dans 30 minutes",
                    style: AppTextStyles.body(fontWeight: "bold"),
                  ),
                  Row(
                    children: [
                      Text(
                        "Code de livraison ",
                        style: AppTextStyles.body(size: "text7"),
                      ),
                      GradientText(
                        "N3466",
                        style: AppTextStyles.body(fontWeight: "bold"),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const Divider(
            color: AppColors.lightGrey,
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Double fromage burger (2)...",
                    style: AppTextStyles.body(),
                  ),
                  Row(
                    children: [
                      GradientText(
                        "26 500 F CFA",
                        style: AppTextStyles.body(fontWeight: "bold"),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: AppColors.mediumGrey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        "2 articles",
                        style: AppTextStyles.body(
                            size: "text7", color: AppColors.mediumGrey),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: AppColors.mediumGrey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        "Paiement cash",
                        style: AppTextStyles.body(
                            size: "text7", color: AppColors.mediumGrey),
                      ),
                    ],
                  ),
                ],
              ),
              PrimaryButton(
                height: 30,
                text: "Détails",
                onPressed: () => _showOrderDetailsDialog(context),
              )
            ],
          ),
        ],
      ),
    );
  }

  void _showOrderDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Stack(
          children: [
            Dialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: SingleChildScrollView(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GradientText(
                        "Votre commande",
                        style: AppTextStyles.body(
                            fontWeight: "bold", size: "text4"),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Text(
                            "Vous avez 2 articles chez ",
                            style: AppTextStyles.body(),
                          ),
                          GradientText(
                            "Agha",
                            style: AppTextStyles.body(fontWeight: "bold"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildOrderItem(
                        "Double Burger au fromage",
                        "8 500 F CFA",
                        "assets/images/food1.png",
                      ),
                      const SizedBox(height: 10),
                      _buildOrderItem(
                        "Burger au poulet",
                        "8 500 F CFA",
                        "assets/images/food2.png",
                      ),
                      const Divider(height: 30, color: AppColors.lightGrey),
                      _buildPriceRow(
                          "Double fromage burger (2)", "17 000 F CFA"),
                      _buildPriceRow("Bangalore", "8 500 F CFA"),
                      _buildPriceRow("Frais de services", "1 500 F CFA"),
                      _buildPriceRow("Livraison", "1 000 F CFA"),
                      const SizedBox(height: 20),
                      _buildPriceRow("Total", "26 500 F CFA", isTotal: true),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        text: "Annuler la course",
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(
                              context, AppRoutes.cancelorderscreen);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 10,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: const Icon(TablerIcons.x,
                      color: AppColors.black, size: 20),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrderItem(String title, String price, String imagePath) {
    return SizedBox(
      height: 60,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              imagePath,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body(),
                ),
                GradientText(
                  price,
                  style: AppTextStyles.body(fontWeight: "bold"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String price, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          isTotal
              ? GradientText(
                  label,
                  style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
                )
              : Text(
                  label,
                  style: AppTextStyles.body(
                    size: "text7",
                    fontWeight: "regular",
                  ),
                ),
          isTotal
              ? GradientText(
                  price,
                  style: AppTextStyles.body(fontWeight: "bold", size: "text5"),
                )
              : Text(
                  price,
                  style: AppTextStyles.body(size: "text7"),
                ),
        ],
      ),
    );
  }

  Widget _buildDeliveryStatus() {
    return Container(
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
                  widget.hasOrder
                      ? SizedBox(
                          height: 70,
                          child: Row(
                            children: [
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(
                                    TablerIcons.circle_filled,
                                    color: Colors.orange,
                                    size: 20,
                                  ),
                                  CustomPaint(
                                    painter: DashedLinePainter(
                                      color: AppColors.mediumGrey,
                                    ),
                                    size: const Size(2, 20),
                                  ),
                                  ShaderMask(
                                    shaderCallback: (bounds) {
                                      return AppColors.linearGradient
                                          .createShader(bounds);
                                    },
                                    child: const Icon(
                                        TablerIcons.map_pin_filled,
                                        color: Colors.red,
                                        size: 20),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Restaurant Agha - Marcory Zone 4",
                                        style: AppTextStyles.body(
                                            fontWeight: "bold"),
                                      ),
                                      Text(
                                        "Prise en charge • dans",
                                        style: AppTextStyles.body(
                                            color: AppColors.mediumGrey),
                                      ),
                                    ],
                                  ),
                                  // Container(
                                  //   height: 20,
                                  //   width: 1,
                                  //   color: AppColors.lightGrey,
                                  // ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Tour Ivoire - VGE",
                                        style: AppTextStyles.body(
                                            fontWeight: "bold"),
                                      ),
                                      Text(
                                        "Livraison • dans 30 minutes",
                                        style: AppTextStyles.body(
                                            color: AppColors.mediumGrey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      : Column(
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
                          ],
                        ),
                  SizedBox(
                    height: 30,
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          backgroundImage:
                              AssetImage("assets/images/livreur.jpg"),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GradientText(
                              "Souleymane O",
                              style: AppTextStyles.body(fontWeight: "bold"),
                            ),
                            Text(
                              "Livreur 0145425765",
                              style: AppTextStyles.body(
                                  color: AppColors.mediumGrey),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _handleCommunication('whatsapp'),
                              child: Image.asset('assets/images/whapic.png'),
                            ),
                            const SizedBox(width: 20),
                            GestureDetector(
                              onTap: () => _handleCommunication('call'),
                              child: Image.asset('assets/images/callpic.png'),
                            ),
                            const SizedBox(width: 20),
                            GestureDetector(
                              onTap: () => _handleCommunication('message'),
                              child: Image.asset('assets/images/mespic.png'),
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
                          return AppColors.linearGradient.createShader(bounds);
                        },
                        child: const Icon(
                          TablerIcons.receipt,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ...List.generate(
                        4,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: ShaderMask(
                            shaderCallback: (bounds) {
                              return AppColors.linearGradient
                                  .createShader(bounds);
                            },
                            child: const CircleAvatar(
                              radius: 3,
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Icône du milieu (soup/package)
                      widget.hasOrder
                          ? ShaderMask(
                              shaderCallback: (bounds) {
                                return (_isFirstStepCompleted ||
                                        _isFullPathCompleted)
                                    ? AppColors.linearGradient
                                        .createShader(bounds)
                                    : const LinearGradient(
                                            colors: [Colors.grey, Colors.grey])
                                        .createShader(bounds);
                              },
                              child: const Icon(TablerIcons.soup,
                                  color: Colors.white),
                            )
                          : Icon(TablerIcons.package, color: Colors.grey),
                      const SizedBox(width: 8),
                      // Points et icône de livraison
                      ...List.generate(
                        4,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: _isFullPathCompleted
                              ? ShaderMask(
                                  shaderCallback: (bounds) {
                                    return AppColors.linearGradient
                                        .createShader(bounds);
                                  },
                                  child: const CircleAvatar(
                                    radius: 3,
                                    backgroundColor: Colors.white,
                                  ),
                                )
                              : const CircleAvatar(
                                  radius: 3,
                                  backgroundColor: Colors.grey,
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _isFullPathCompleted
                          ? ShaderMask(
                              shaderCallback: (bounds) {
                                return AppColors.linearGradient
                                    .createShader(bounds);
                              },
                              child: const Icon(Icons.delivery_dining,
                                  color: Colors.white),
                            )
                          : const Icon(Icons.delivery_dining,
                              color: Colors.grey),
                      const SizedBox(width: 8),
                      // Derniers points et icône
                      ...List.generate(
                        4,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: _isFullPathCompleted
                              ? ShaderMask(
                                  shaderCallback: (bounds) {
                                    return AppColors.linearGradient
                                        .createShader(bounds);
                                  },
                                  child: const CircleAvatar(
                                    radius: 3,
                                    backgroundColor: Colors.white,
                                  ),
                                )
                              : const CircleAvatar(
                                  radius: 3,
                                  backgroundColor: Colors.grey,
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _isFullPathCompleted
                          ? ShaderMask(
                              shaderCallback: (bounds) {
                                return AppColors.linearGradient
                                    .createShader(bounds);
                              },
                              child: const Icon(Icons.check_circle_outline,
                                  color: Colors.white),
                            )
                          : const Icon(Icons.check_circle_outline,
                              color: Colors.grey),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.hasOrder
                          ? (_isFirstStepCompleted
                              ? "Le coursier est au resto et attend le colis"
                              : "Le coursier se dirige vers le restaurant dans 2 minutes")
                          : "Le coursier se dirige vers l'endroit dans 2 minutes",
                      style:
                          AppTextStyles.body(color: Colors.grey, size: "text7")
                              .copyWith(fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // Ajouter cette nouvelle méthode
  void _showDeliveryCodeDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GradientText(
                  "Vérification du code de livraison",
                  style: AppTextStyles.body(fontWeight: "bold", size: "text4"),
                ),
                const SizedBox(height: 20),
                Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      "Entrez le code de livraison que vous avez reçu en Inbox",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(size: "text7"),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 40,
                  child: TextField(
                    style: AppTextStyles.body(),
                    decoration: InputDecoration(
                      hintText: 'Code',
                      hintStyle: AppTextStyles.body(),
                      filled: true,
                      fillColor: AppColors.textFieldColor,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  text: "Valider",
                  onPressed: () {
                    Navigator.pop(context);
                    _showSuccessDialog(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 1,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    TablerIcons.check,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                GradientText(
                  "Félicitation",
                  style: AppTextStyles.title(fontWeight: "bold"),
                ),
                const SizedBox(height: 10),
                Text(
                  "Vous avez reçu votre colis",
                  style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
                ),
                const SizedBox(height: 10),
                Text(
                  "Nous espérons que vous avez apprécié le déroulement de cette opération",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(
                    size: "text7",
                    color: AppColors.mediumGrey,
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  text: "Noter la course",
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.ratescreen);
                    // Ajouter la navigation vers l'écran de notation
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
