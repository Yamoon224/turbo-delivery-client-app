import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import 'chat_screen.dart';

class MessagesContainer extends StatefulWidget {
  final Function(int)? onUpdateIndex;
  final int? currentIndex;

  const MessagesContainer({
    super.key,
    this.onUpdateIndex,
    this.currentIndex,
  });

  @override
  State<MessagesContainer> createState() => _MessagesContainerState();
}

class _MessagesContainerState extends State<MessagesContainer> {
  bool _showUnreadOnly = false;
  final courseDetails = {
    'title': 'Double Burger au fromage',
    'imagePath': 'assets/images/burger.png',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientText("Mes messages", style: AppTextStyles.title()),
        const SizedBox(height: 10),
        Expanded(
          child: Column(
            children: [
              TextField(
                style: AppTextStyles.body(),
                decoration: InputDecoration(
                  hintText: "Chercher dans l'historique",
                  filled: true,
                  fillColor: AppColors.lightGrey.withOpacity(0.2),
                  hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
                  prefixIcon: const Icon(TablerIcons.search, size: 25),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(34),
                    borderSide: const BorderSide(color: AppColors.lightGrey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(34),
                    borderSide: const BorderSide(color: AppColors.lightGrey),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(34),
                    borderSide: const BorderSide(color: AppColors.lightGrey),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(34),
                    borderSide: const BorderSide(color: AppColors.lightGrey),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(34),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Boutons de filtrage
              Row(
                children: [
                  _buildFilterButton(
                    text: "Tous les messages",
                    isSelected: !_showUnreadOnly,
                    onPressed: () => setState(() => _showUnreadOnly = false),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterButton(
                    text: "Non lus (1)",
                    isSelected: _showUnreadOnly,
                    onPressed: () => setState(() => _showUnreadOnly = true),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Liste des messages
              Expanded(
                child: ListView.separated(
                  itemCount: 4,
                  separatorBuilder: (context, index) => Divider(
                    color: AppColors.lightGrey.withOpacity(0.4),
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    bool isUnread = index == 0;
                    if (_showUnreadOnly && !isUnread) {
                      return const SizedBox.shrink();
                    }
                    return _buildMessageTile(isUnread: isUnread);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterButton({
    required String text,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.linearGradient : null,
          color: isSelected ? null : Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          text,
          style: AppTextStyles.body(
            color: isSelected ? AppColors.white : AppColors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageTile({required bool isUnread}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        backgroundImage: AssetImage("assets/images/logoturbo.png"),
      ),
      title: Text(
        "Turbo Service",
        style: AppTextStyles.body(
            size: "text4", fontWeight: isUnread ? "bold" : "regular"),
      ),
      subtitle: Text(
        "Cher coursier, le restaurant Agha...",
        style: AppTextStyles.body(
            fontWeight: isUnread ? "bold" : "regular",
            color: AppColors.darkGrey),
      ),
      trailing:
          Text("13:58", style: AppTextStyles.body(color: AppColors.mediumGrey)),
      onTap: () async {
        final result = await Navigator.pushNamed(
          context,
          AppRoutes.chatscreen,
          arguments: {
            'shopName': 'Turbo Service',
            'shopImage': 'assets/images/turboicon.png',
            'item': courseDetails,
            'isCustomerService': true,
          },
        );
        if (result == "orderdone") {
          if (widget.onUpdateIndex != null) {
            widget.onUpdateIndex!(0);
          }
        }
      },
    );
  }
}
