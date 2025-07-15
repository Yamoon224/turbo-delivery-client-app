import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbols.dart';
import 'package:turbodeliveryclient/widgets/custom_loading_overlay.dart';

import '../api/api_client.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../services/api_service.dart';
import '../models/order_model.dart';

class OrdersContainer extends StatefulWidget {
  const OrdersContainer({super.key});

  @override
  State<OrdersContainer> createState() => _OrdersContainerState();
}

class _OrdersContainerState extends State<OrdersContainer> {
  String? _sortOption;
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  bool _isLoading = true;
  List<OrderModel> _orders = [];
  bool _mounted = true;
  Map<String, String> _orderStates = {
    "PENDING": "En attente",
    "ACCEPTED": "Acceptée",
    "REJECTED": "Rejetée",
    "DELIVERED": "Livrée",
    "CANCELLED": "Annulée",
  };

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }

  Future<void> _loadOrders() async {
    try {
      if (!_mounted) return;
      setState(() => _isLoading = true);
      final orders = await _apiService.getOrder();
      if (!_mounted) return;
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    } catch (e) {
      if (!_mounted) return;
      setState(() => _isLoading = false);
      debugPrint('Erreur lors du chargement des commandes: $e');
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date inconnue';
    try {
      final formatter = DateFormat('EEEE dd MMMM yyyy', 'fr_FR');
      String formattedDate = formatter.format(date);
      return formattedDate[0].toUpperCase() + formattedDate.substring(1);
    } catch (e) {
      return 'Date invalide';
    }
  }

  void _sortOrders(String? option) {
    if (option == null) return;

    setState(() {
      switch (option) {
        case 'Date':
          _orders.sort((a, b) => (b.dateCreation ?? DateTime(0))
              .compareTo(a.dateCreation ?? DateTime(0)));
        case 'Coût':
          _orders.sort(
              (a, b) => (b.totalAmount ?? 0).compareTo(a.totalAmount ?? 0));
      }
      _sortOption = option;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GradientText(
              'Mes commandes',
              style: AppTextStyles.title(),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    PopupMenuButton<String>(
                        offset: const Offset(50, 0),
                        color: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        onSelected: (String value) {
                          _sortOrders(value);
                        },
                        itemBuilder: (BuildContext context) {
                          return <String>['Date', 'Coût'].map((String value) {
                            return PopupMenuItem<String>(
                              value: value,
                              child: Text(value, style: AppTextStyles.body()),
                            );
                          }).toList();
                        },
                        child: Row(
                          children: [
                            const Icon(TablerIcons.sort_descending),
                            const SizedBox(width: 10),
                            Text('Trier par', style: AppTextStyles.body()),
                          ],
                        )),
                    const SizedBox(width: 10),
                    if (_sortOption != null)
                      Text(_sortOption!,
                          style:
                              AppTextStyles.body(color: AppColors.primaryRed)),
                  ],
                ),
              ],
            ),
            if (_isLoading)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: const Center(
                  child: CustomLoadingOverlay(),
                ),
              )
            else if (_orders.isEmpty)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: Center(
                  child: Text(
                    'Aucune commande trouvée',
                    style: AppTextStyles.body(),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    final showDate = index == 0 ||
                        _orders[index - 1].dateCreation?.day !=
                            order.dateCreation?.day ||
                        _orders[index - 1].dateCreation?.month !=
                            order.dateCreation?.month ||
                        _orders[index - 1].dateCreation?.year !=
                            order.dateCreation?.year;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showDate) ...[
                          GradientText(
                            _formatDate(order.dateCreation),
                            style: AppTextStyles.body(
                              fontWeight: "bold",
                              size: "text3",
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.orderdonescreen,
                              arguments: {
                                'orderId': order.id,
                              },
                            );
                          },
                          child: _buildOrderCard(
                            restaurant: "KFC",
                            status: _orderStates[order.orderState] ??
                                'Statut inconnu',
                            statusColor: _getStatusColor(order.orderState),
                            price: '${order.totalAmount ?? 0} F CFA',
                            productName: order.orderItems?.first.platId ??
                                'Produit inconnu',
                            imagePath: 'assets/images/pizza.jpg',
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return AppColors.primaryRed;
      default:
        return Colors.orange;
    }
  }

  Widget _buildOrderCard({
    required String restaurant,
    required String status,
    required Color statusColor,
    String? price,
    required String productName,
    required String imagePath,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec le nom du restaurant et le statut
          Row(
            children: [
              Text(restaurant,
                  style: AppTextStyles.body(
                    fontWeight: "bold",
                  )),
              const SizedBox(width: 25),
              Text(
                status,
                style: AppTextStyles.body(
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  imagePath,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              // Informations
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      style: AppTextStyles.body(
                        fontWeight: "bold",
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (price != null)
                      GradientText(
                        price,
                        style: AppTextStyles.body(
                          size: "text5",
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
