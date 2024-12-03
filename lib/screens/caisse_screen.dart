// import 'package:flutter/material.dart';
// import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

// import '../routes/app_routes.dart';
// import '../utils/app_text_styles.dart';
// import '../utils/appcolors.dart';
// import '../widgets/custom_loading_overlay.dart';
// import '../widgets/gradient_text.dart';
// import '../widgets/primary_button.dart';

// class CaisseScreen extends StatefulWidget {
//   const CaisseScreen({super.key});

//   @override
//   State<CaisseScreen> createState() => _CaisseScreenState();
// }

// class _CaisseScreenState extends State<CaisseScreen>
//     with TickerProviderStateMixin {
//   late TabController _paymentTabController;
//   bool _isLoading = false;

//   Map<String, String?> _thirdPartyInfo = {};

//   DateTime _selectedDate = DateTime.now();
//   TimeOfDay _selectedTime = TimeOfDay.now();
//   bool _isDeliveryScheduled = false;

//   void _onSuivantPressed() async {
//     setState(() {
//       _isLoading = true;
//     });
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => const Dialog(
//         child: CustomLoadingOverlay(),
//       ),
//     );
//     await Future.delayed(const Duration(seconds: 3));
//     Navigator.of(context).pop();

//     setState(() {
//       _isLoading = false;
//     });

//     Navigator.pop(context);
//     Navigator.pop(context);
//     Navigator.pop(context);
//     Navigator.pop(context);

//     // Logique pour passer à l'étape suivante
//   }

//   @override
//   void initState() {
//     super.initState();
//     _paymentTabController = TabController(length: 2, vsync: this);
//   }

//   @override
//   void dispose() {
//     _paymentTabController.dispose();
//     super.dispose();
//   }

//   List<Map<String, dynamic>> orderItems = [
//     {
//       'name': 'Double Burger au fromage',
//       'image': 'assets/images/food4.png',
//       'price': 8500,
//       'quantity': 1,
//     },
//     {
//       'name': 'Burger au poulet',
//       'image': 'assets/images/food3.png',
//       'price': 8500,
//       'quantity': 1,
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('À la caisse'),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildOrderSection(),
//               const SizedBox(height: 16),
//               _buildDeliverySection(),
//               const SizedBox(height: 10),
//               _buildProgramDeliveryButton(),
//               const SizedBox(height: 20),
//               _buildPaymentMethodSection(),
//               const SizedBox(height: 20),
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 20),
//                 child: PrimaryButton(
//                   onPressed: _isLoading ? null : _onSuivantPressed,
//                   text: 'Valider la commande',
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderSection() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         border: Border.all(color: AppColors.lightGrey),
//         borderRadius: BorderRadius.circular(15),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           GradientText(
//             'Votre commande',
//             style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Text(
//                 'Vous avez ${orderItems.length} articles chez',
//                 style: AppTextStyles.body(),
//               ),
//               GradientText(
//                 ' Agha',
//                 style: AppTextStyles.body(fontWeight: "bold"),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           ListView.separated(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: orderItems.length,
//             separatorBuilder: (_, __) => const SizedBox(height: 16),
//             itemBuilder: (context, index) {
//               final item = orderItems[index];
//               return _buildOrderItem(
//                 item['name'],
//                 item['image'],
//                 item['price'],
//                 item['quantity'],
//                 index,
//               );
//             },
//           ),
//           _buildOrderSummary(),
//         ],
//       ),
//     );
//   }

//   Widget _buildDeliverySection() {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: AppColors.lightGrey),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           GradientText(
//             'Livraison à',
//             style: AppTextStyles.body(
//               size: "text4",
//               fontWeight: "bold",
//             ),
//           ),
//           const SizedBox(height: 10),
//           _buildDeliveryInfo(),
//           const SizedBox(height: 10),
//           _buildGiftSection(),
//         ],
//       ),
//     );
//   }

//   Widget _buildDeliveryInfo() {
//     return Row(
//       children: [
//         Container(
//           width: 60,
//           height: 60,
//           decoration: BoxDecoration(
//             image: const DecorationImage(
//               image: AssetImage('assets/images/map.png'),
//               fit: BoxFit.cover,
//             ),
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       _thirdPartyInfo['position'] ??
//                           'Ajoutez des informations sur la destination',
//                       style: AppTextStyles.body(),
//                     ),
//                   ),
//                   _buildQuantityButton(
//                     TablerIcons.plus,
//                     AppColors.primaryRed,
//                     gradient: AppColors.linearGradient,
//                     onPressed: () async {
//                       final result = await Navigator.pushNamed(
//                               context, AppRoutes.addpositionscreen)
//                           as Map<String, dynamic>?;

//                       if (result != null) {
//                         setState(() {
//                           _thirdPartyInfo = {
//                             ..._thirdPartyInfo,
//                             'position': result['position'],
//                           };
//                         });
//                       }
//                     },
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 5),
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: _buildPhoneNumberSection(),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildPhoneNumberSection() {
//     return GestureDetector(
//       onTap: () {
//         // Action pour modifier le numéro de téléphone
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(70),
//           color: AppColors.lightGrey.withOpacity(0.5),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(TablerIcons.phone, size: 20),
//             const SizedBox(width: 5),
//             Text(
//               "+225 05 05 06 88 99",
//               style: AppTextStyles.body(),
//             ),
//             const SizedBox(width: 5),
//             Container(
//               height: 25,
//               width: 25,
//               decoration: const BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: AppColors.lightOrange,
//               ),
//               child: const Center(
//                 child: Icon(
//                   TablerIcons.edit,
//                   color: AppColors.white,
//                   size: 15,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildProgramDeliveryButton() {
//     return GestureDetector(
//       onTap: () {
//         showModalBottomSheet(
//           context: context,
//           backgroundColor: Colors.transparent,
//           builder: (context) => _buildDeliveryScheduleBottomSheet(),
//         );
//       },
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(15),
//           border: Border.all(color: Colors.grey.shade300),
//         ),
//         child: Row(
//           children: [
//             const Icon(TablerIcons.calendar_month, size: 20),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Livraison",
//                     style: AppTextStyles.body(
//                       size: "text7",
//                       color: AppColors.mediumGrey,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     _isDeliveryScheduled
//                         ? "${_isToday(_selectedDate) ? "Aujourd'hui" : _formatDate(_selectedDate)} à ${_selectedTime.format(context)}"
//                         : "Programmer la livraison",
//                     style: AppTextStyles.body(fontWeight: "semibold"),
//                   ),
//                 ],
//               ),
//             ),
//             const Icon(TablerIcons.chevron_right,
//                 size: 20, color: AppColors.lightGrey),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDeliveryScheduleBottomSheet() {
//     return StatefulBuilder(
//       builder: (context, setModalState) {
//         // Renommé setState en setModalState pour éviter la confusion
//         return Container(
//           padding: const EdgeInsets.all(16),
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               GradientText(
//                 'Programmer la livraison',
//                 style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
//               ),
//               const SizedBox(height: 20),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   _buildTimeSelector(
//                     value: _selectedTime.hour.toString().padLeft(2, '0'),
//                     onPlus: () {
//                       setState(() {
//                         final newHour = (_selectedTime.hour + 1) % 24;
//                         _selectedTime = TimeOfDay(
//                             hour: newHour, minute: _selectedTime.minute);
//                       });
//                     },
//                     onMinus: () {
//                       setState(() {
//                         final newHour = (_selectedTime.hour - 1 + 24) % 24;
//                         _selectedTime = TimeOfDay(
//                             hour: newHour, minute: _selectedTime.minute);
//                       });
//                     },
//                   ),
//                   const SizedBox(width: 20),
//                   _buildTimeSelector(
//                     value: _selectedTime.minute.toString().padLeft(2, '0'),
//                     onPlus: () {
//                       setState(() {
//                         final newMinute = (_selectedTime.minute + 1) % 60;
//                         _selectedTime = TimeOfDay(
//                             hour: _selectedTime.hour, minute: newMinute);
//                       });
//                     },
//                     onMinus: () {
//                       setState(() {
//                         final newMinute = (_selectedTime.minute - 1 + 60) % 60;
//                         _selectedTime = TimeOfDay(
//                             hour: _selectedTime.hour, minute: newMinute);
//                       });
//                     },
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               Row(
//                 children: [
//                   GestureDetector(
//                     onTap: () async {
//                       final DateTime? picked = await showDatePicker(
//                         context: context,
//                         initialEntryMode: DatePickerEntryMode.calendarOnly,
//                         initialDate: _selectedDate,
//                         firstDate: DateTime.now(),
//                         lastDate: DateTime.now().add(const Duration(days: 30)),
//                         builder: (context, child) {
//                           return Theme(
//                             data: Theme.of(context).copyWith(
//                               colorScheme: const ColorScheme.light(
//                                 primary: AppColors.primaryRed,
//                                 onPrimary: Colors.white,
//                                 surface: Colors.white,
//                                 onSurface: Colors.black,
//                               ),
//                             ),
//                             child: child!,
//                           );
//                         },
//                       );
//                       if (picked != null) {
//                         setState(() {
//                           _selectedDate = picked;
//                         });
//                       }
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 20, vertical: 10),
//                       decoration: BoxDecoration(
//                         color: AppColors.lightGrey.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         _isToday(_selectedDate)
//                             ? "Aujourd'hui"
//                             : "Sélectionner",
//                         style: AppTextStyles.body(),
//                       ),
//                     ),
//                   ),
//                   const Spacer(),
//                   Text(
//                     _formatDate(_selectedDate),
//                     style: AppTextStyles.body(fontWeight: "semibold"),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               PrimaryButton(
//                 onPressed: () {
//                   // Mettre à jour l'état du widget parent
//                   setState(() {
//                     _isDeliveryScheduled = true;
//                   });
//                   // Mettre à jour l'état de la modal
//                   setModalState(() {});
//                   Navigator.pop(context);
//                 },
//                 text: 'Enregistrer',
//               ),
//               const SizedBox(height: 10),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildTimeSelector({
//     required String value,
//     required VoidCallback onPlus,
//     required VoidCallback onMinus,
//   }) {
//     return Container(
//       width: 73,
//       height: 115,
//       decoration: BoxDecoration(
//         color: Colors.grey[100],
//         borderRadius: BorderRadius.circular(15),
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           IconButton(
//             onPressed: onPlus,
//             icon: const Icon(Icons.add, size: 20),
//           ),
//           Text(
//             value,
//             style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
//           ),
//           IconButton(
//             onPressed: onMinus,
//             icon: const Icon(Icons.remove, size: 20),
//           ),
//         ],
//       ),
//     );
//   }

//   // Ajoutez ces fonctions utilitaires
//   bool _isToday(DateTime date) {
//     final now = DateTime.now();
//     return date.year == now.year &&
//         date.month == now.month &&
//         date.day == now.day;
//   }

//   String _formatDate(DateTime date) {
//     final jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
//     final jour = jours[date.weekday - 1];
//     return '$jour ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
//   }

//   Widget _buildGiftSection() {
//     if (_thirdPartyInfo?['name'] != null) {
//       return Container(
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           border: Border.all(color: AppColors.lightGrey),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Row(
//           children: [
//             const Icon(TablerIcons.gift),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   GradientText(
//                     'Envoi à Mr ${_thirdPartyInfo!['name']}',
//                     style:
//                         AppTextStyles.body(size: "text5", fontWeight: "bold"),
//                   ),
//                   Text(
//                     "Retirer ce contact, si c'est vous le destinataire",
//                     style: AppTextStyles.body(
//                         size: "text7", color: AppColors.mediumGrey),
//                   ),
//                 ],
//               ),
//             ),
//             IconButton(
//               icon: const Icon(TablerIcons.minus, color: AppColors.primaryRed),
//               onPressed: () {
//                 setState(() {
//                   _thirdPartyInfo = {
//                     'position': _thirdPartyInfo!['position']!,
//                     'name': null,
//                     'phone': null,
//                   };
//                 });
//               },
//             ),
//           ],
//         ),
//       );
//     } else {
//       return GestureDetector(
//         onTap: () async {
//           final result = await Navigator.pushNamed(
//                   context, AppRoutes.thirdpartyinformationsscreen)
//               as Map<String, String>?;
//           if (result != null) {
//             setState(() {
//               _thirdPartyInfo = {
//                 ...?_thirdPartyInfo,
//                 'name': result['name']!,
//                 'phone': result['phone']!,
//               };
//             });
//           }
//         },
//         child: Container(
//           height: 53,
//           padding: const EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             color: AppColors.lightGreen.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Row(
//             children: [
//               const Icon(TablerIcons.gift),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Vous envoyez à une tierce personne',
//                       style: AppTextStyles.body(size: "text5"),
//                     ),
//                     Text(
//                       'Ajoutez sa destination',
//                       style: AppTextStyles.body(size: "text7"),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//   }

//   // Mise à jour de la méthode _buildOrderItem
//   Widget _buildOrderItem(
//       String name, String imagePath, int price, int quantity, int index) {
//     return SizedBox(
//       height: 80,
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(15),
//             child: Image.asset(
//               imagePath,
//               width: 80,
//               height: 80,
//               fit: BoxFit.cover,
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   name,
//                   style: AppTextStyles.body(size: "text4"),
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Container(
//                       height: 32,
//                       width: 100,
//                       padding: const EdgeInsets.symmetric(horizontal: 10),
//                       decoration: BoxDecoration(
//                         color: AppColors.lightGrey.withOpacity(0.3),
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           _buildQuantityButton(
//                             TablerIcons.minus,
//                             AppColors.lightGrey,
//                             onPressed: () => _updateQuantity(index, -1),
//                           ),
//                           Text('$quantity'),
//                           _buildQuantityButton(
//                             TablerIcons.plus,
//                             AppColors.primaryRed,
//                             gradient: AppColors.linearGradient,
//                             onPressed: () => _updateQuantity(index, 1),
//                           ),
//                         ],
//                       ),
//                     ),
//                     GradientText(
//                       '${price.toString()} F CFA',
//                       style: AppTextStyles.body(size: "text4"),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Mise à jour de la méthode _buildQuantityButton
//   Widget _buildQuantityButton(IconData icon, Color color,
//       {Gradient? gradient, VoidCallback? onPressed}) {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         height: 20,
//         width: 20,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           gradient: gradient,
//           color: color,
//         ),
//         child: Icon(icon, size: 15, color: AppColors.white),
//       ),
//     );
//   }

//   // Nouvelle méthode pour mettre à jour la quantité
//   void _updateQuantity(int index, int change) {
//     setState(() {
//       orderItems[index]['quantity'] =
//           (orderItems[index]['quantity'] + change).clamp(0, 99);
//       if (orderItems[index]['quantity'] == 0) {
//         orderItems.removeAt(index);
//       }
//     });
//   }

//   // Mise à jour de la méthode _buildOrderSummary
//   Widget _buildOrderSummary() {
//     int total = 0;
//     for (var item in orderItems) {
//       total += ((item['price'] as int) * (item['quantity'] as int));
//     }

//     return Column(
//       children: [
//         for (var item in orderItems)
//           _buildSummaryRow('${item['name']} (${item['quantity']})',
//               '${(item['price'] * item['quantity'])} F CFA'),
//         _buildSummaryRow('Frais de services', '1 500 F CFA'),
//         _buildSummaryRow('Livraison', '1 000 F CFA'),
//         const Divider(height: 32, color: AppColors.lightGrey),
//         _buildSummaryRow('Total', '${(total + 2500)} F CFA', isTotal: true),
//       ],
//     );
//   }

//   Widget _buildSummaryRow(String label, String amount, {bool isTotal = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           isTotal
//               ? GradientText(label,
//                   style: AppTextStyles.body(fontWeight: "bold", size: "text4"))
//               : Text(label, style: AppTextStyles.body()),
//           isTotal
//               ? GradientText(amount,
//                   style: AppTextStyles.body(fontWeight: "bold", size: "text4"))
//               : Text(amount, style: AppTextStyles.body()),
//         ],
//       ),
//     );
//   }

//   Widget _buildPaymentMethodSection() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: AppColors.lightGrey),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           GradientText(
//             'Moyen de paiement',
//             style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
//           ),
//           const SizedBox(height: 16),
//           SizedBox(
//             height: 40,
//             width: double.infinity,
//             child: TabBar(
//               controller: _paymentTabController,
//               tabAlignment: TabAlignment.fill, // Changé de center à fill
//               isScrollable: false, // Changé de true à false
//               dividerHeight: 0,
//               indicatorSize: TabBarIndicatorSize.tab,
//               labelStyle: AppTextStyles.body(color: AppColors.white),
//               unselectedLabelStyle: AppTextStyles.body(color: AppColors.black),
//               indicator: BoxDecoration(
//                 gradient: AppColors.linearGradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               tabs: const [
//                 SizedBox(
//                   height: 40,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center, // Ajouté
//                     children: [
//                       Icon(TablerIcons.cash, color: AppColors.lightGrey),
//                       SizedBox(width: 10),
//                       Tab(
//                         child: Text(
//                           'En espèces',
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 SizedBox(
//                   height: 40,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center, // Ajouté
//                     children: [
//                       Tab(
//                         child: Text(
//                           'Payer en ligne',
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//               padding: EdgeInsets.zero,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../models/dish_model.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/custom_loading_overlay.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../models/cart_item_model.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';

class CaisseScreen extends StatefulWidget {
  const CaisseScreen({super.key});

  @override
  State<CaisseScreen> createState() => _CaisseScreenState();
}

class _CaisseScreenState extends State<CaisseScreen>
    with TickerProviderStateMixin {
  late TabController _paymentTabController;
  bool _isLoading = false;

  Map<String, String?> _thirdPartyInfo = {};

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isDeliveryScheduled = false;

  final ApiService _apiService = ApiService(UserRepository(ApiClient()));

  List<CartItemModel> get orderItems =>
      Provider.of<CartProvider>(context, listen: false).itemsWithDetails;

  void _onSuivantPressed() async {
    setState(() {
      _isLoading = true;
    });
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Dialog(
        child: CustomLoadingOverlay(),
      ),
    );
    await Future.delayed(const Duration(seconds: 3));
    Navigator.of(context).pop();

    setState(() {
      _isLoading = false;
    });

    Navigator.pop(context);
    Navigator.pop(context);
    Navigator.pop(context);
    Navigator.pop(context);

    // Logique pour passer à l'étape suivante
  }

  @override
  void initState() {
    super.initState();
    _paymentTabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _paymentTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('À la caisse'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOrderSection(),
              const SizedBox(height: 16),
              _buildDeliverySection(),
              const SizedBox(height: 10),
              _buildProgramDeliveryButton(),
              const SizedBox(height: 20),
              _buildPaymentMethodSection(),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: PrimaryButton(
                  onPressed: _isLoading ? null : _onSuivantPressed,
                  text: 'Valider la commande',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSection() {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final items = cartProvider.itemsWithDetails;
        final total = cartProvider.totalAmount;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.lightGrey),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientText(
                'Votre commande',
                style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Vous avez ${items.length} articles chez',
                    style: AppTextStyles.body(),
                  ),
                  GradientText(
                    ' ${cartProvider.currentRestaurant?.nomEtablissement ?? ""}',
                    style: AppTextStyles.body(fontWeight: "bold"),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _buildOrderItem(item);
                },
              ),
              _buildOrderSummary(total),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrderItem(CartItemModel item) {
    return Consumer<CartProvider>(builder: (context, cartProvider, _) {
      if (item.dish == null) {
        return const SizedBox(); // ou un widget d'erreur approprié
      }

      return SizedBox(
        height: 80,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: item.dish?.imageUrl != null &&
                      item.dish!.imageUrl!.isNotEmpty
                  ? Image.network(
                      getFilePathResto(item.dish!.imageUrl!),
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[300],
                        child: const Icon(Icons.error),
                      ),
                    )
                  : Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.dish?.libelle ?? '',
                    style: AppTextStyles.body(size: "text4"),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCartControls(item.dish!, cartProvider, item),
                      GradientText(
                        '${item.totalAmount} F CFA',
                        style: AppTextStyles.body(size: "text4"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildCartControls(
      DishModel dish, CartProvider cartProvider, CartItemModel cartItem) {
    return Container(
      height: 32,
      width: 100,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withOpacity(0.3),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 20,
            width: 20,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightGrey,
            ),
            child: GestureDetector(
              child: const Icon(TablerIcons.minus,
                  size: 15, color: AppColors.white),
              onTap: () async {
                HapticFeedback.lightImpact();
                final updatedCartItem = CartItemModel(
                  id: cartItem.id,
                  productId: dish.id,
                  quantity: 1,
                  itemType: 'FOOD',
                  status: 1,
                  deleted: false,
                  dateCreation: DateTime.now(),
                  dateEdition: DateTime.now(),
                  productPrice: dish.price,
                  totalAmount: dish.price,
                  dish: dish,
                );

                try {
                  await _apiService.addToCart(updatedCartItem);
                  cartProvider.addItem(cartItem);
                } catch (e) {
                  debugPrint('Erreur lors de la mise à jour du panier: $e');
                }
              },
            ),
          ),
          Text('${cartItem.quantity}'),
          Container(
            height: 20,
            width: 20,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.linearGradient,
            ),
            child: GestureDetector(
              child: const Icon(TablerIcons.plus,
                  size: 15, color: AppColors.white),
              onTap: () async {
                final cartItemUpdate = CartItemModel(
                  id: cartItem.id,
                  productId: dish.id,
                  quantity: 1,
                  itemType: 'FOOD',
                  status: 1,
                  deleted: false,
                  dateCreation: cartItem.dateCreation,
                  dateEdition: DateTime.now(),
                  productPrice: dish.price,
                  totalAmount: dish.price * (cartItem.quantity! + 1),
                  dish: dish,
                );

                try {
                  await _apiService.addToCart(cartItemUpdate);
                  cartProvider.addItem(cartItemUpdate);
                } catch (e) {
                  print('Erreur lors de la mise à jour du panier: $e');
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(double total) {
    return Column(
      children: [
        _buildSummaryRow('Sous-total', '${total.toStringAsFixed(0)} F CFA'),
        _buildSummaryRow('Frais de services', '1 500 F CFA'),
        _buildSummaryRow('Livraison', '1 000 F CFA'),
        const Divider(height: 32, color: AppColors.lightGrey),
        _buildSummaryRow('Total', '${(total + 2500).toStringAsFixed(0)} F CFA',
            isTotal: true),
      ],
    );
  }

  Widget _buildDeliverySection() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GradientText(
            'Livraison à',
            style: AppTextStyles.body(
              size: "text4",
              fontWeight: "bold",
            ),
          ),
          const SizedBox(height: 10),
          _buildDeliveryInfo(),
          const SizedBox(height: 10),
          _buildGiftSection(),
        ],
      ),
    );
  }

  Widget _buildDeliveryInfo() {
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: AssetImage('assets/images/map.png'),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _thirdPartyInfo['position'] ??
                          'Ajoutez des informations sur la destination',
                      style: AppTextStyles.body(),
                    ),
                  ),
                  _buildQuantityButton(
                    TablerIcons.plus,
                    AppColors.primaryRed,
                    gradient: AppColors.linearGradient,
                    onPressed: () async {
                      final result = await Navigator.pushNamed(
                              context, AppRoutes.addpositionscreen)
                          as Map<String, dynamic>?;

                      if (result != null) {
                        setState(() {
                          _thirdPartyInfo = {
                            ..._thirdPartyInfo,
                            'position': result['position'],
                          };
                        });
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Align(
                alignment: Alignment.centerLeft,
                child: _buildPhoneNumberSection(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneNumberSection() {
    return GestureDetector(
      onTap: () {
        // Action pour modifier le numéro de téléphone
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(70),
          color: AppColors.lightGrey.withOpacity(0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(TablerIcons.phone, size: 20),
            const SizedBox(width: 5),
            Text(
              "+225 05 05 06 88 99",
              style: AppTextStyles.body(),
            ),
            const SizedBox(width: 5),
            Container(
              height: 25,
              width: 25,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightOrange,
              ),
              child: const Center(
                child: Icon(
                  TablerIcons.edit,
                  color: AppColors.white,
                  size: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgramDeliveryButton() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => _buildDeliveryScheduleBottomSheet(),
        );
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
          children: [
            const Icon(TablerIcons.calendar_month, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Livraison",
                    style: AppTextStyles.body(
                      size: "text7",
                      color: AppColors.mediumGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isDeliveryScheduled
                        ? "${_isToday(_selectedDate) ? "Aujourd'hui" : _formatDate(_selectedDate)} à ${_selectedTime.format(context)}"
                        : "Programmer la livraison",
                    style: AppTextStyles.body(fontWeight: "semibold"),
                  ),
                ],
              ),
            ),
            const Icon(TablerIcons.chevron_right,
                size: 20, color: AppColors.lightGrey),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryScheduleBottomSheet() {
    return StatefulBuilder(
      builder: (context, setModalState) {
        // Renommé setState en setModalState pour éviter la confusion
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientText(
                'Programmer la livraison',
                style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTimeSelector(
                    value: _selectedTime.hour.toString().padLeft(2, '0'),
                    onPlus: () {
                      setState(() {
                        final newHour = (_selectedTime.hour + 1) % 24;
                        _selectedTime = TimeOfDay(
                            hour: newHour, minute: _selectedTime.minute);
                      });
                    },
                    onMinus: () {
                      setState(() {
                        final newHour = (_selectedTime.hour - 1 + 24) % 24;
                        _selectedTime = TimeOfDay(
                            hour: newHour, minute: _selectedTime.minute);
                      });
                    },
                  ),
                  const SizedBox(width: 20),
                  _buildTimeSelector(
                    value: _selectedTime.minute.toString().padLeft(2, '0'),
                    onPlus: () {
                      setState(() {
                        final newMinute = (_selectedTime.minute + 1) % 60;
                        _selectedTime = TimeOfDay(
                            hour: _selectedTime.hour, minute: newMinute);
                      });
                    },
                    onMinus: () {
                      setState(() {
                        final newMinute = (_selectedTime.minute - 1 + 60) % 60;
                        _selectedTime = TimeOfDay(
                            hour: _selectedTime.hour, minute: newMinute);
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialEntryMode: DatePickerEntryMode.calendarOnly,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: AppColors.primaryRed,
                                onPrimary: Colors.white,
                                surface: Colors.white,
                                onSurface: Colors.black,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setState(() {
                          _selectedDate = picked;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.lightGrey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _isToday(_selectedDate)
                            ? "Aujourd'hui"
                            : "Sélectionner",
                        style: AppTextStyles.body(),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(_selectedDate),
                    style: AppTextStyles.body(fontWeight: "semibold"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                onPressed: () {
                  // Mettre à jour l'état du widget parent
                  setState(() {
                    _isDeliveryScheduled = true;
                  });
                  // Mettre à jour l'état de la modal
                  setModalState(() {});
                  Navigator.pop(context);
                },
                text: 'Enregistrer',
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimeSelector({
    required String value,
    required VoidCallback onPlus,
    required VoidCallback onMinus,
  }) {
    return Container(
      width: 73,
      height: 115,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            onPressed: onPlus,
            icon: const Icon(Icons.add, size: 20),
          ),
          Text(
            value,
            style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
          ),
          IconButton(
            onPressed: onMinus,
            icon: const Icon(Icons.remove, size: 20),
          ),
        ],
      ),
    );
  }

  // Ajoutez ces fonctions utilitaires
  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _formatDate(DateTime date) {
    final jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    final jour = jours[date.weekday - 1];
    return '$jour ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Widget _buildGiftSection() {
    if (_thirdPartyInfo?['name'] != null) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGrey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(TablerIcons.gift),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientText(
                    'Envoi à Mr ${_thirdPartyInfo!['name']}',
                    style:
                        AppTextStyles.body(size: "text5", fontWeight: "bold"),
                  ),
                  Text(
                    "Retirer ce contact, si c'est vous le destinataire",
                    style: AppTextStyles.body(
                        size: "text7", color: AppColors.mediumGrey),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(TablerIcons.minus, color: AppColors.primaryRed),
              onPressed: () {
                setState(() {
                  _thirdPartyInfo = {
                    'position': _thirdPartyInfo!['position']!,
                    'name': null,
                    'phone': null,
                  };
                });
              },
            ),
          ],
        ),
      );
    } else {
      return GestureDetector(
        onTap: () async {
          final result = await Navigator.pushNamed(
                  context, AppRoutes.thirdpartyinformationsscreen)
              as Map<String, String>?;
          if (result != null) {
            setState(() {
              _thirdPartyInfo = {
                ...?_thirdPartyInfo,
                'name': result['name']!,
                'phone': result['phone']!,
              };
            });
          }
        },
        child: Container(
          height: 53,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.lightGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(TablerIcons.gift),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Vous envoyez à une tierce personne',
                      style: AppTextStyles.body(size: "text5"),
                    ),
                    Text(
                      'Ajoutez sa destination',
                      style: AppTextStyles.body(size: "text7"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  // Mise à jour de la méthode _buildQuantityButton
  Widget _buildQuantityButton(IconData icon, Color color,
      {Gradient? gradient, VoidCallback? onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 20,
        width: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          color: color,
        ),
        child: Icon(icon, size: 15, color: AppColors.white),
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GradientText(
            'Moyen de paiement',
            style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            width: double.infinity,
            child: TabBar(
              controller: _paymentTabController,
              tabAlignment: TabAlignment.fill, // Changé de center à fill
              isScrollable: false, // Changé de true à false
              dividerHeight: 0,
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: AppTextStyles.body(color: AppColors.white),
              unselectedLabelStyle: AppTextStyles.body(color: AppColors.black),
              indicator: BoxDecoration(
                gradient: AppColors.linearGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              tabs: const [
                SizedBox(
                  height: 40,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center, // Ajouté
                    children: [
                      Icon(TablerIcons.cash, color: AppColors.lightGrey),
                      SizedBox(width: 10),
                      Tab(
                        child: Text(
                          'En espèces',
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center, // Ajouté
                    children: [
                      Tab(
                        child: Text(
                          'Payer en ligne',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body()),
          Text(
            value,
            style: AppTextStyles.body(
              fontWeight: isTotal ? "bold" : "regular",
            ),
          ),
        ],
      ),
    );
  }
}
