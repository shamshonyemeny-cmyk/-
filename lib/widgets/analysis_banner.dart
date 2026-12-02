import 'package:flutter/material.dart';
import '../services/theme_service.dart';

/// شريط تقدم أنيق يظهر أثناء قيام ML Kit بتحليل الصور الجديدة في الخلفية
class AnalysisBanner extends StatelessWidget {
  const AnalysisBanner({
    super.key,
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            AppColors.mintGreen.withOpacity(isDark ? 0.22 : 0.12),
            AppColors.skyBlue.withOpacity(isDark ? 0.22 : 0.12),
          ],
        ),
        border: Border.all(
          color: AppColors.mintGreen.withOpacity(0.28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.mintGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'جاري فرز الصور ذكياً ($current من $total)...',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.skyBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor:
                  isDark ? Colors.white12 : Colors.white.withOpacity(0.7),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.mintGreen),
            ),
          ),
        ],
      ),
    );
  }
}
