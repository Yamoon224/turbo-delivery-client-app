// import 'package:flutter/animation.dart';
//
// void _initAnimation() {
//   _animationController = AnimationController(
//     vsync: this,
//     duration: const Duration(milliseconds: 1000),
//   );
//
//   _animations = List.generate(
//     favorites.length,
//         (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: Interval(
//           (index / favorites.length) * 0.5,
//           ((index + 1) / favorites.length) * 0.5,
//           curve: Curves.easeOut,
//         ),
//       ),
//     ),
//   );
//
//   _animationController.forward();
// }