import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';

class PrimaryButton extends StatefulWidget {
  final String text;
  final IconData? icon;
  final void Function()? onPressed;
  final double? width;
  final double? height;
  final Gradient? gradient;
  final bool isDisabled;
  final String? fontSize;
  final bool animate;

  const PrimaryButton({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.width,
    this.height = 50,
    this.gradient,
    this.isDisabled = false,
    this.fontSize,
    this.animate = false,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.animate) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted || !widget.animate) return false;
      await _controller.forward();
      await _controller.reverse();
      return widget.animate;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              elevation: 0,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              side: const BorderSide(color: Colors.transparent),
            ),
            onPressed: widget.isDisabled
                ? null
                : widget
                    .onPressed, // Désactiver le bouton si isDisabled est vrai
            child: Ink(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                gradient: widget.gradient ?? AppColors.linearGradient,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    widget.icon != null
                        ? Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Icon(widget.icon, color: AppColors.white),
                          )
                        : const SizedBox(),
                    Text(
                      widget.text,
                      style: AppTextStyles.body(
                        color: AppColors.white,
                        fontWeight: "bold",
                        size: widget.fontSize ?? 'text6',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.isDisabled)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
