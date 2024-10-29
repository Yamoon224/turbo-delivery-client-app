import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class OrdersContainer extends StatefulWidget {
  const OrdersContainer({super.key});

  @override
  State<OrdersContainer> createState() => _OrdersContainerState();
}

class _OrdersContainerState extends State<OrdersContainer> {
  // Ajouter la déclaration de la variable
  String? _sortOption;

  // Ajout de la structure de données pour les commandes
  final List<Map<String, dynamic>> _orders = [
    {
      'date': 'Lundi 03 Avril 2024',
      'orders': [
        {
          'restaurant': 'Agha',
          'status': 'Livraison effectuée',
          'statusColor': Colors.green,
          'price': '5 500 F CFA',
          'productName': 'Pizza 4 parts au fromage',
          'imagePath': 'assets/images/pizza.png',
        },
      ]
    },
    {
      'date': 'Mercredi 26 Février 2024',
      'orders': [
        {
          'restaurant': 'Agha',
          'status': 'Livraison effectuée',
          'statusColor': Colors.green,
          'price': '5 500 F CFA',
          'productName': 'Pizza 4 parts au fromage',
          'imagePath': 'assets/images/pizza.png',
        },
        {
          'restaurant': 'Agha',
          'status': 'Livraison annulée',
          'statusColor': AppColors.primaryRed,
          'productName': 'Pizza 4 parts au fromage',
          'imagePath': 'assets/images/pizza.png',
        },
        {
          'restaurant': 'Agha',
          'status': 'Livraison annulée',
          'statusColor': AppColors.primaryRed,
          'productName': 'Pizza 4 parts au fromage',
          'imagePath': 'assets/images/pizza.png',
        },
        {
          'restaurant': 'Agha',
          'status': 'Livraison effectuée',
          'statusColor': Colors.green,
          'price': '5 500 F CFA',
          'productName': 'Pizza 4 parts au fromage',
          'imagePath': 'assets/images/pizza.png',
        },
        {
          'restaurant': 'Agha',
          'status': 'Livraison effectuée',
          'statusColor': Colors.green,
          'price': '5 500 F CFA',
          'productName': 'Pizza 4 parts au fromage',
          'imagePath': 'assets/images/pizza.png',
        },
      ]
    },
  ];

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
                          setState(() {
                            _sortOption = value;
                          });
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

            // Remplacer le Padding contenant la liste des commandes par:
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _orders.length,
                itemBuilder: (context, index) {
                  final dayOrders = _orders[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GradientText(
                        dayOrders['date'],
                        style: AppTextStyles.body(
                          fontWeight: "bold",
                          size: "text4",
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...List.generate(
                        dayOrders['orders'].length,
                        (orderIndex) {
                          final order = dayOrders['orders'][orderIndex];
                          return Column(
                            children: [
                              _buildOrderCard(
                                restaurant: order['restaurant'],
                                status: order['status'],
                                statusColor: order['statusColor'],
                                price: order['price'],
                                productName: order['productName'],
                                imagePath: order['imagePath'],
                              ),
                              if (orderIndex < dayOrders['orders'].length - 1)
                                const SizedBox(height: 16),
                            ],
                          );
                        },
                      ),
                      if (index < _orders.length - 1)
                        const SizedBox(height: 24),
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

  Widget _buildOrderCard({
    required String restaurant,
    required String status,
    required Color statusColor,
    String? price,
    required String productName,
    required String imagePath,
  }) {
    return Card(
      elevation: 0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              imagePath,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(restaurant, style: AppTextStyles.body()),
                    Text(
                      status,
                      style: AppTextStyles.body(color: statusColor),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  productName,
                  style: AppTextStyles.body(size: "text7"),
                ),
                if (price != null) ...[
                  const SizedBox(height: 8),
                  GradientText(
                    price,
                    style: AppTextStyles.body(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
