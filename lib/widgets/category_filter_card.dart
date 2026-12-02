import 'dart:io';
import 'package:flutter/material.dart';
import '../models/object_category.dart';
import '../models/photo_item.dart';
import '../services/theme_service.dart';

/// بطاقة الفلتر الجاهز في تبويب الأشياء
class CategoryFilterCard extends StatelessWidget {
  const CategoryFilterCard({
    super.key,
    required this.category,
    required this.count,
    required this.previewPhoto,
    required this.isSelected,
    required this.onTap,
  });

  final ObjectCategory category;
  final int count;
  final PhotoItem? previewPhoto;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isSelected
              ? LinearGradient(
                  colors: [category.startColor, category.endColor],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                )
              : null,
          color: isSelected
              ? null
              : (isDark ? AppColors.darkCard : Colors.white),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : (isDark
                    ? AppColors.skyLight.withOpacity(0.16)
                    : category.startColor.withOpacity(0.22)),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isSelected ? category.startColor : Colors.black)
                  .withOpacity(isSelected ? 0.25 : 0.04),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isSelected
                    ? Colors.white.withOpacity(0.22)
                    : category.startColor.withOpacity(0.14),
              ),
              child: previewPhoto != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        File(previewPhoto!.filePath),
                        fit: BoxFit.cover,
                        cacheWidth: 160,
                        errorBuilder: (_, __, ___) => Icon(
                          category.icon,
                          color: isSelected ? Colors.white : category.startColor,
                        ),
                      ),
                    )
                  : Icon(
                      category.icon,
                      color: isSelected ? Colors.white : category.startColor,
                      size: 26,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    category.arabicName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? AppColors.darkText : AppColors.lightText),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count صورة',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white.withOpacity(0.9)
                          : (isDark
                              ? AppColors.darkSubtext
                              : AppColors.lightSubtext),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              category.icon,
              size: 20,
              color: isSelected
                  ? Colors.white.withOpacity(0.95)
                  : category.endColor.withOpacity(0.65),
            ),
          ],
        ),
      ),
    );
  }
}
