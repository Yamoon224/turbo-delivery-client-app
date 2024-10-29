import 'package:flutter/material.dart';

import '../utils/appcolors.dart';

Widget buildSideArc(/*String type8*/) {
  return Stack(
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black12),
          shape: BoxShape.circle,
        ),
      ),
      Positioned(
        right: 0,
        child: Container(
          width: 15,
          height: 30,
          decoration: const BoxDecoration(color: AppColors.white),
        ),
      ),
      Positioned(
        right: 1,
        child: Container(
          width: 15,
          height: 30,
          decoration: const BoxDecoration(color: AppColors.white),
        ),
      ),
    ],
  );
}
