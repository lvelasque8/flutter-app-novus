import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Barra horizontal con el degradado cyan de la marca.
class AppGradientBar extends StatelessWidget {
  const AppGradientBar({
    super.key,
    required this.value,
    this.height = 6,
  });

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fill = value.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.gray200),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: fill,
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.chartGradient),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
