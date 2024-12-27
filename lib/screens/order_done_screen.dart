import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl/intl.dart';
import 'package:turbodeliveryclient/utils/snackbar_utils.dart';

import '../api/api_client.dart';
import '../models/dish_model.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/build_side_arc.dart';
import '../widgets/custom_loading_overlay.dart';
import '../widgets/gradient_text.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';
import '../repositories/user_repository.dart';

class OrderDoneScreen extends StatefulWidget {
  final String orderId;

  const OrderDoneScreen({super.key, required this.orderId});

  @override
  State<OrderDoneScreen> createState() => _OrderDoneScreenState();
}

class _OrderDoneScreenState extends State<OrderDoneScreen> {
  OrderModel? orderDetails;
  List<DishModel> orderPlats = [];
  static const double serviceCharge = 100;
  static const double deliveryFee = 4000;

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  Future<void> _fetchOrderDetails() async {
    try {
      final ApiService apiService = ApiService(UserRepository(ApiClient()));
      print(widget.orderId);
      final data = await apiService.getOrderDetails(widget.orderId);
      final order = data['order'];
      final plats = data['plats'];

      if (mounted) {
        setState(() {
          orderDetails = order;
          orderPlats = plats;
        });
      }
    } catch (e) {
      print(e);
      SnackBarUtils.showError(
          context: context, message: "Une erreur est survenue");
    }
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
    if (orderDetails == null) {
      return const Scaffold(
        body: SafeArea(
          child: Center(
            child: CustomLoadingOverlay(),
          ),
        ),
      );
    }

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text("Détails de la commande"),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientText(
                    'Votre commande',
                    style:
                        AppTextStyles.body(size: "text4", fontWeight: "bold"),
                  ),
                  const SizedBox(height: 20),

                  // Liste des articles
                  ...orderPlats.map((item) {
                    final imagePath = getFilePathResto(item.imageUrl);
                    return OrderItem(
                      image: imagePath,
                      title: item.libelle,
                      price: "${item.price} F CFA",
                    );
                  }),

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
                            _buildOrderRow("Sous-total",
                                "${(orderDetails!.totalAmount ?? 0) - (orderDetails!.serviceFee ?? 0) - (orderDetails!.deliveryFee ?? 0)} F CFA"),
                            _buildOrderRow("Frais de services",
                                "${orderDetails!.serviceFee ?? 0} F CFA"),
                            _buildOrderRow("Livraison",
                                "${orderDetails!.deliveryFee ?? 0} F CFA"),
                            const Divider(
                                height: 20, color: AppColors.lightGrey),
                            _buildOrderRow("Total",
                                "${orderDetails!.totalAmount ?? 0} F CFA",
                                isTotal: true),
                            const SizedBox(height: 20),
                            _buildInfoRow("Mode de paiement",
                                orderDetails!.paymentMethod ?? ""),
                            _buildInfoRow("Code de livraison", "55616"),
                            _buildInfoRow("Destinataire",
                                orderPlats[0].restaurant.nomEtablissement),
                            _buildInfoRow("Numéro de téléphone",
                                orderDetails!.recipientPhone ?? ""),
                            _buildInfoRow("Adresse",
                                "${orderDetails!.address?.libelle ?? ''} ${orderDetails!.address?.batName ?? ''} ${orderDetails!.address?.numeroPorte ?? ''}"),
                            _buildInfoRow("Date et heure",
                                _formatDateTime(orderDetails!.dateCreation)),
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
      ],
    );
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return "";
    final formatter = DateFormat('EEE dd/MM/yy à HH:mm', 'fr_FR');
    return formatter.format(dateTime);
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
          child: Image.network(
            image,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.error),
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
