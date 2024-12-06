import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../models/address_model.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class CourierAskingScreen extends StatefulWidget {
  const CourierAskingScreen({super.key});

  @override
  State<CourierAskingScreen> createState() => _CourierAskingScreenState();
}

class _CourierAskingScreenState extends State<CourierAskingScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _receiverController = TextEditingController();
  final TextEditingController _receiverPhoneController =
      TextEditingController();
  Map? pickupPosition;
  Map? destinationPosition;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text("Demander un coursier"),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GradientText("Votre commande",
                            style: AppTextStyles.body(
                                size: "text4", fontWeight: "bold")),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _controller,
                          style: AppTextStyles.body(),
                          decoration: InputDecoration(
                            hintText: "Ecrivez ce que vous voulez transporter",
                            hintStyle:
                                AppTextStyles.body(color: Colors.grey[500]!),
                            filled: true,
                            fillColor: AppColors.lightGrey.withOpacity(0.3),
                            prefixIcon: const Icon(TablerIcons.package,
                                size: 20, color: AppColors.mediumGrey),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 12),
                          ),
                        ),
                        const SizedBox(height: 20),
                        GradientText("Détails de livraison",
                            style: AppTextStyles.body(
                                size: "text4", fontWeight: "bold")),
                        const SizedBox(height: 15),
                        _buildDeliveryDetailItem(
                          onTap: () async {
                            final result = await Navigator.pushNamed(
                                context, AppRoutes.addpositionscreen,
                                arguments: {'typePosition': 'pickup'});
                            if (result != null) {
                              setState(() {
                                pickupPosition = {
                                  'type': 'pickup',
                                  'position': (result as AddressModel).position,
                                };
                              });
                            }
                          },
                          icon: TablerIcons.circle_filled,
                          color: Colors.amber,
                          text: pickupPosition != null
                              ? (pickupPosition!['position'] as String)
                              : "Prise en charge du colis",
                        ),
                        const SizedBox(height: 15),
                        _buildDeliveryDetailItem(
                          onTap: () async {
                            final result = await Navigator.pushNamed(
                                context, AppRoutes.addpositionscreen,
                                arguments: {'typePosition': 'destination'});
                            if (result != null) {
                              setState(() {
                                destinationPosition = {
                                  'type': 'destination',
                                  'position': (result as AddressModel).position,
                                };
                              });
                            }
                          },
                          icon: TablerIcons.map_pin_filled,
                          color: Colors.red,
                          text: destinationPosition != null
                              ? (destinationPosition!['position'] as String)
                              : "Destination",
                        ),
                        const SizedBox(height: 20),
                        GradientText("Destinataire",
                            style: AppTextStyles.body(
                                size: "text4", fontWeight: "bold")),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _receiverController,
                          style: AppTextStyles.body(),
                          decoration: InputDecoration(
                            hintText: "Nom du destinataire",
                            hintStyle:
                                AppTextStyles.body(color: Colors.grey[500]!),
                            filled: true,
                            fillColor: AppColors.lightGrey.withOpacity(0.3),
                            prefixIcon: const Icon(TablerIcons.user,
                                size: 20, color: AppColors.mediumGrey),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 12),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _receiverPhoneController,
                          style: AppTextStyles.body(),
                          decoration: InputDecoration(
                            hintText: "+225 Numéro de téléphone",
                            hintStyle:
                                AppTextStyles.body(color: Colors.grey[500]!),
                            filled: true,
                            fillColor: AppColors.lightGrey.withOpacity(0.3),
                            prefixIcon: const Icon(TablerIcons.phone,
                                size: 20, color: AppColors.mediumGrey),
                            suffixIcon: Container(
                              padding: const EdgeInsets.all(5),
                              margin: const EdgeInsets.only(right: 15),
                              decoration: const BoxDecoration(
                                gradient: AppColors.linearGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(TablerIcons.address_book,
                                  size: 20, color: AppColors.white),
                            ),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 12),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildProgramDeliveryButton(),
                        const SizedBox(height: 15),
                        _buildCostDetails(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: PrimaryButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.racescreen, arguments: {
                  "hasOrder": false,
                  "orderItem": null,
                });
              },
              text: "Confirmer la commande",
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryDetailItem(
      {required IconData icon,
      required Color color,
      required String text,
      required Function() onTap}) {
    return InkWell(
      onTap: onTap,
      child: ListTile(
        minTileHeight: 40,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: AppColors.lightGrey)),
        leading: Icon(
          icon,
          color: color,
          size: 15,
        ),
        title:
            Text(text, style: AppTextStyles.body(color: AppColors.mediumGrey)),
        trailing:
            const Icon(TablerIcons.chevron_right, color: AppColors.lightGrey),
      ),
    );
  }

  Widget _buildProgramDeliveryButton() {
    return GestureDetector(
      onTap: () async {
        DateTimeRange? dateRange = await showDateRangePicker(
          context: context,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (BuildContext context, Widget? child) {
            return Theme(
              data: ThemeData().copyWith(
                primaryColor: AppColors.primaryRed,
                colorScheme: ColorScheme(
                  brightness: Brightness.light,
                  primary: AppColors.primaryRed,
                  onPrimary: Colors.white,
                  primaryContainer: AppColors.primaryRed,
                  secondary: AppColors.primaryRed.withOpacity(0.2),
                  onSecondary: Colors.white,
                  error: Colors.red,
                  onError: Colors.white,
                  surface: Colors.white,
                  onSurface: Colors.black,
                ),
              ),
              child: child!,
            );
          },
        );

        if (dateRange != null) {
          // Traiter la plage de dates sélectionnée
          print("Date de début : ${dateRange.start}");
          print("Date de fin : ${dateRange.end}");
          // Vous pouvez ajouter ici la logique pour gérer les dates sélectionnées
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(TablerIcons.calendar_month, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Programmer la livraison",
                style: AppTextStyles.body(fontWeight: "semibold"),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(TablerIcons.chevron_right,
                size: 20, color: AppColors.lightGrey),
          ],
        ),
      ),
    );
  }

  Widget _buildCostDetails() {
    return Column(
      children: [
        _buildCostRow("Frais de service", "100 F CFA"),
        Divider(color: AppColors.lightGrey.withOpacity(0.5)),
        _buildCostRow("Livraison", "1 000 F CFA"),
        Divider(color: AppColors.lightGrey.withOpacity(0.5)),
        _buildTotalRow("TOTAL", "1 100 F CFA"),
      ],
    );
  }

  Widget _buildCostRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.body()),
        Text(amount, style: AppTextStyles.body(fontWeight: "semibold")),
      ],
    );
  }

  Widget _buildTotalRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GradientText(label,
            style: AppTextStyles.body(fontWeight: "bold", size: "text5")),
        GradientText(amount,
            style: AppTextStyles.body(fontWeight: "bold", size: "text5")),
      ],
    );
  }
}
