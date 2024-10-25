import 'package:flutter/material.dart';

import '../utils/appcolors.dart';

class GradientSwitch extends StatefulWidget {
  final LinearGradient activeGradient;
  final Color inactiveColor;

  const GradientSwitch({
    super.key,
    this.activeGradient = AppColors.linearGradient,
    this.inactiveColor = Colors.grey,
  });

  @override
  GradientSwitchState createState() => GradientSwitchState();
}

class GradientSwitchState extends State<GradientSwitch>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _positionAnimation;
  bool _value = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _positionAnimation = Tween<double>(begin: 5.0, end: 20.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_value) {
          _animationController.reverse();
        } else {
          _animationController.forward();
        }
        _value = !_value;
      },
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Container(
            width: 50.0,
            height: 30.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.0),
              gradient: _value ? widget.activeGradient : null,
              color: _value ? null : widget.inactiveColor,
            ),
            child: Stack(
              alignment: Alignment.center, // Centrer verticalement
              children: [
                Positioned(
                  left: _positionAnimation.value,
                  child: Container(
                    width: 23.0,
                    height: 23.0,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
