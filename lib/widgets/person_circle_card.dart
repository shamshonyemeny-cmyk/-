import 'dart:io';
import 'package:flutter/material.dart';
import '../models/person_group.dart';
import '../services/theme_service.dart';

/// بطاقة الشخص الدائرية في تبويب الأشخاص مع دعم الضغط المطول لتعديل الاسم
class PersonCircleCard extends StatelessWidget {
  const PersonCircleCard({
    super.key,
    required this.person,
    required this.onTap,
    required this.onLongPress,
  });

  final PersonGroup person;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alignX = (person.faceCenterX * 2 - 1).clamp(-0.7, 0.7);
    final alignY = (person.faceCenterY * 2 - 1).clamp(-0.7, 0.7);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(3.5),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.brandGradient,
                ),
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor:
                      isDark ? AppColors.darkCard : AppColors.skySoft,
                  child: ClipOval(
                    child: SizedBox(
                      width: 88,
                      height: 88,
                      child: Image.file(
                        File(person.avatarFilePath),
                        fit: BoxFit.cover,
                        alignment: Alignment(alignX, alignY),
                        cacheWidth: 260,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person_rounded,
                          size: 40,
                          color: AppColors.skyBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -2,
                left: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.skyBlue : AppColors.mintGreen,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBackground
                          : AppColors.lightBackground,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    '${person.photoIds.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            person.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          Text(
            'اضغط مطولاً للتسمية',
            style: TextStyle(
              fontSize: 10,
              color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
            ),
          ),
        ],
      ),
    );
  }
}
