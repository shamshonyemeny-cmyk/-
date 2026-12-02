import 'package:flutter/material.dart';
import '../services/theme_service.dart';

/// مربع البحث العلوي باللغة العربية وزر تصفية المفضلة السريع
class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({
    super.key,
    required this.query,
    required this.favoritesOnly,
    required this.onQueryChanged,
    required this.onToggleFavorites,
  });

  final String query;
  final bool favoritesOnly;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onToggleFavorites;

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? AppColors.skyLight.withOpacity(0.18)
                    : AppColors.mintGreen.withOpacity(0.22),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.18 : 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _controller,
              onChanged: widget.onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث باسم الشخص أو بالشيء (طعام، سيارة...)',
                hintStyle: TextStyle(
                  fontSize: 13.5,
                  color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: isDark ? AppColors.mintLight : AppColors.mintGreen,
                ),
                suffixIcon: widget.query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 19),
                        onPressed: () {
                          _controller.clear();
                          widget.onQueryChanged('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: 'عرض المفضلة فقط',
          child: InkWell(
            onTap: widget.onToggleFavorites,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: widget.favoritesOnly
                    ? const LinearGradient(
                        colors: [Colors.redAccent, Color(0xFFFB7185)],
                      )
                    : null,
                color: widget.favoritesOnly
                    ? null
                    : (isDark ? AppColors.darkCard : Colors.white),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.favoritesOnly
                      ? Colors.transparent
                      : (isDark
                          ? AppColors.skyLight.withOpacity(0.18)
                          : AppColors.mintGreen.withOpacity(0.22)),
                ),
              ),
              child: Icon(
                widget.favoritesOnly
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: widget.favoritesOnly
                    ? Colors.white
                    : (isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
