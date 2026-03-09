import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class HartyLogo extends StatelessWidget {
  final double size;

  const HartyLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8B83FF),
            AppColors.primary,
            Color(0xFF5550E8),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.favorite_rounded,
          size: size * 0.48,
          color: Colors.white,
        ),
      ),
    );
  }
}
