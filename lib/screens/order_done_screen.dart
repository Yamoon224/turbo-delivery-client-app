import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/build_side_arc.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class OrderDoneScreen extends StatefulWidget {
  const OrderDoneScreen({super.key});

  @override
  State<OrderDoneScreen> createState() => _OrderDoneScreenState();
}

class _OrderDoneScreenState extends State<OrderDoneScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showTopSnackBar(
        context: context,
        message: 'Votre avis a été pris en compte. Merci !',
      );
    });
  }

  void showTopSnackBar({
    required BuildContext context,
    required String message,
  }) {
    OverlayState? overlay = Overlay.of(context);
    OverlayEntry? overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
        child: Material(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: AppColors.lightGrey),
            borderRadius: BorderRadius.circular(15),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Text(
                  message,
                  style: AppTextStyles.body(),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry?.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text("Votre commande"),
            automaticallyImplyLeading: false,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titre principal
                  GradientText(
                    "Votre commande",
                    style:
                        AppTextStyles.body(size: "text4", fontWeight: "bold"),
                  ),
                  const SizedBox(height: 20),

                  // Liste des articles
                  const OrderItem(
                    image: "assets/images/food1.png",
                    title: "Double Burger au fromage",
                    price: "8 500 F CFA",
                  ),
                  const SizedBox(height: 16),
                  const OrderItem(
                    image: "assets/images/food2.png",
                    title: "Burger au poulet",
                    price: "8 500 F CFA",
                  ),
                  const SizedBox(height: 30),
                  // Détails de la commande
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: AppColors.lightGrey),
                          color: Colors.white,
                        ),
                        child: Column(
                          children: [
                            _buildOrderRow(
                                "Double fromage burger (2)", "17 000 F CFA"),
                            _buildOrderRow("Bungalore", "8 500 F CFA"),
                            _buildOrderRow("Frais de services", "100 F CFA"),
                            _buildOrderRow("Livraison", "1 000 F CFA"),
                            const Divider(
                                height: 20, color: AppColors.lightGrey),
                            _buildOrderRow("Total", "26 500 F CFA",
                                isTotal: true),
                            const SizedBox(height: 20),
                            _buildInfoRow("Payé en espèces", ""),
                            _buildInfoRow("Code de livraison", "55616"),
                            _buildInfoRow("Destinataire", "Sandrine Assi"),
                            _buildInfoRow("Numéro de téléphone", "0356056591"),
                            _buildInfoRow("Adresse", "Tour Ivoire-VGE"),
                            _buildInfoRow(
                                "Date et heure", "Sam 06/04/24 à 10:30"),
                          ],
                        ),
                      ),
                      Positioned(
                        right: -15,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: buildSideArc(),
                        ),
                      ),
                      Positioned(
                        left: -15,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: Transform.scale(
                            scaleX: -1,
                            child: buildSideArc(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.5),
                  spreadRadius: 1,
                  blurRadius: 10,
                ),
              ],
            ),
            child: PrimaryButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, "orderdone");
              },
              text: 'Retourner à l\'accueil',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.body(
              color: isTotal
                  ? const Color(0xFFFF0000)
                  : Colors
                      .black, // Utiliser une couleur par défaut au lieu de null
              fontWeight: isTotal ? "bold" : "regular",
            ),
          ),
          Text(
            value,
            style: AppTextStyles.body(
              color: isTotal
                  ? const Color(0xFFFF0000)
                  : Colors
                      .black, // Utiliser une couleur par défaut au lieu de null
              fontWeight: isTotal ? "bold" : "regular",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body()),
          Text(value, style: AppTextStyles.body()),
        ],
      ),
    );
  }
}

// Widget pour chaque article de la commande
class OrderItem extends StatelessWidget {
  final String image;
  final String title;
  final String price;

  const OrderItem({
    required this.image,
    required this.title,
    required this.price,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Image du produit
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.asset(
            image,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 16),
        // Détails du produit
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.body(),
          ),
        ),
        // Prix
        GradientText(
          price,
          style: AppTextStyles.body(),
        ),
      ],
    );
  }
}
