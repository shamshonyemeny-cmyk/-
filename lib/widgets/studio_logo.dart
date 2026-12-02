import 'package:flutter/material.dart';
import '../services/theme_service.dart';

/// شعار تطبيق Studio - استوديو بتدرج الأخضر النعناعي والأزرق السماوي
class StudioLogo extends StatelessWidget {
  const StudioLogo({
    super.key,
    this.size = 44,
    this.showText = false,
  });

  final double size;
  final bool showText;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final emblem = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.30),
        boxShadow: [
          BoxShadow(
            color: AppColors.mintGreen.withOpacity(0.28),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.auto_awesome_mosaic_rounded,
            color: Colors.white.withOpacity(0.95),
            size: size * 0.56,
          ),
          Positioned(
            bottom: size * 0.14,
            left: size * 0.14,
            child: Container(
              width: size * 0.22,
              height: size * 0.22,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lens_blur_rounded,
                size: size * 0.15,
                color: AppColors.skyBlue,
              ),
            ),
          ),
        ],
      ),
    );

    if (!showText) return emblem;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        emblem,
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'استوديو',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            Text(
              'Studio',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.skyLight : AppColors.skyBlue,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
