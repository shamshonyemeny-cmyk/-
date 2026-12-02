import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/photo_item.dart';
import '../services/theme_service.dart';

/// عنصر عرض الصورة داخل الشبكة المتدرجة مع دعم Hero والصور المحلية والشبكية
class PhotoGridItem extends StatelessWidget {
  const PhotoGridItem({
    super.key,
    required this.photo,
    required this.onTap,
    this.onFavoriteTap,
    this.heroPrefix = 'photo',
  });

  final PhotoItem photo;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: '${heroPrefix}_${photo.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            color: isDark ? AppColors.darkCard : AppColors.mintSoft.withOpacity(0.35),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: photo.aspectRatio,
                  child: _buildImage(isDark),
                ),
                // تدرج خفيف في الأسفل لتحسين وضوح الأيقونات
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.45),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                // شارة المفضلة
                if (photo.isFavorite || onFavoriteTap != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: GestureDetector(
                      onTap: onFavoriteTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: photo.isFavorite
                              ? Colors.redAccent.withOpacity(0.9)
                              : Colors.black.withOpacity(0.32),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          photo.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                // وسم التصنيف الذكي إن وجد
                if (photo.arabicLabels.isNotEmpty)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.48),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        photo.arabicLabels.first,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(bool isDark) {
    if (photo.networkUrl != null && photo.networkUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: photo.networkUrl!,
        fit: BoxFit.cover,
        placeholder: (context, _) => Container(
          color: isDark ? AppColors.darkCard : AppColors.skySoft,
        ),
        errorWidget: (context, _, __) => const Icon(Icons.broken_image_rounded),
      );
    }

    return Image.file(
      File(photo.filePath),
      fit: BoxFit.cover,
      cacheWidth: 480,
      errorBuilder: (context, _, __) => Container(
        color: isDark ? AppColors.darkCard : AppColors.skySoft,
        child: const Center(
          child: Icon(Icons.image_not_supported_rounded, color: Colors.grey),
        ),
      ),
    );
  }
}
