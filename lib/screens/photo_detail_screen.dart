import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/object_category.dart';
import '../models/photo_item.dart';
import '../services/studio_controller.dart';
import '../services/theme_service.dart';

/// شاشة عرض الصورة كاملة مع أزرار: مفضلة، حذف، مشاركة، ومعلومات الصورة
class PhotoDetailScreen extends StatefulWidget {
  const PhotoDetailScreen({
    super.key,
    required this.photos,
    required this.initialIndex,
    required this.controller,
    this.heroPrefix = 'photo',
  });

  final List<PhotoItem> photos;
  final int initialIndex;
  final StudioController controller;
  final String heroPrefix;

  @override
  State<PhotoDetailScreen> createState() => _PhotoDetailScreenState();
}

class _PhotoDetailScreenState extends State<PhotoDetailScreen> {
  late final PageController _pageController;
  late List<PhotoItem> _photos;
  late int _currentIndex;
  bool _showOverlay = true;

  @override
  void initState() {
    super.initState();
    _photos = List<PhotoItem>.from(widget.photos);
    _currentIndex = widget.initialIndex.clamp(0, _photos.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  PhotoItem get _currentPhoto => _photos[_currentIndex];

  Future<void> _toggleFavorite() async {
    await widget.controller.toggleFavorite(_currentPhoto.id);
    setState(() {
      _photos[_currentIndex] = _currentPhoto.copyWith(
        isFavorite: !_currentPhoto.isFavorite,
      );
    });
  }

  Future<void> _sharePhoto() async {
    final file = File(_currentPhoto.filePath);
    if (!file.existsSync()) return;
    await Share.shareXFiles(
      [XFile(file.path)],
      text: _currentPhoto.title,
    );
  }

  Future<void> _deletePhoto() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الصورة'),
        content: const Text('هل أنت متأكد من حذف هذه الصورة نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final target = _currentPhoto;
    final success = await widget.controller.deletePhoto(target);
    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر حذف الصورة من الجهاز')),
      );
      return;
    }

    _photos.removeAt(_currentIndex);
    if (_photos.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      if (_currentIndex >= _photos.length) {
        _currentIndex = _photos.length - 1;
      }
    });
  }

  void _showPhotoInfo() {
    final photo = _currentPhoto;
    final people = widget.controller.peopleInPhoto(photo);
    final dateText = DateFormat('yyyy/MM/dd - hh:mm a', 'ar')
        .format(photo.createdAt);
    final sizeMb = (photo.fileSize / (1024 * 1024)).toStringAsFixed(2);
    final sizeKb = (photo.fileSize / 1024).toStringAsFixed(0);
    final formattedSize = photo.fileSize >= 1024 * 1024
        ? '$sizeMb ميجابايت'
        : '$sizeKb كيلوبايت';

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'معلومات الصورة',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                _infoRow(Icons.image_outlined, 'الاسم', photo.title),
                _infoRow(Icons.calendar_today_rounded, 'التاريخ', dateText),
                _infoRow(
                  Icons.aspect_ratio_rounded,
                  'الأبعاد',
                  '${photo.width} × ${photo.height}',
                ),
                _infoRow(Icons.storage_rounded, 'الحجم', formattedSize),
                if (photo.albumName.isNotEmpty)
                  _infoRow(Icons.folder_outlined, 'الألبوم', photo.albumName),
                if (people.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'الأشخاص في الصورة',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: people
                        .map(
                          (p) => Chip(
                            avatar: const Icon(
                              Icons.person_rounded,
                              size: 16,
                              color: AppColors.mintGreen,
                            ),
                            label: Text(p.name),
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (photo.categories.isNotEmpty ||
                    photo.arabicLabels.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'التصنيف الذكي (ML Kit)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...photo.categories.map((key) {
                        final cat = ObjectCategory.fromKey(key);
                        if (cat == null) return const SizedBox.shrink();
                        return Chip(
                          avatar: Icon(
                            cat.icon,
                            size: 16,
                            color: AppColors.skyBlue,
                          ),
                          label: Text(cat.arabicName),
                        );
                      }),
                      ...photo.arabicLabels.map(
                        (label) => Chip(label: Text(label)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.mintGreen),
          const SizedBox(width: 10),
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _showOverlay = !_showOverlay),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _photos.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final photo = _photos[index];
                return InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Center(
                    child: Hero(
                      tag: '${widget.heroPrefix}_${photo.id}',
                      child: photo.networkUrl != null &&
                              photo.networkUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: photo.networkUrl!,
                              fit: BoxFit.contain,
                            )
                          : Image.file(
                              File(photo.filePath),
                              fit: BoxFit.contain,
                            ),
                    ),
                  ),
                );
              },
            ),
            // الشريط العلوي
            AnimatedOpacity(
              opacity: _showOverlay ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 220),
              child: IgnorePointer(
                ignoring: !_showOverlay,
                child: SafeArea(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.65),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _currentPhoto.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '${_currentIndex + 1} / ${_photos.length}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.75),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // شريط الأزرار السفلي: مفضلة، حذف، مشاركة، معلومات الصورة
            AnimatedOpacity(
              opacity: _showOverlay ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 220),
              child: IgnorePointer(
                ignoring: !_showOverlay,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.72),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.14),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _actionButton(
                            icon: _currentPhoto.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            label: 'مفضلة',
                            color: _currentPhoto.isFavorite
                                ? Colors.redAccent
                                : Colors.white,
                            onTap: _toggleFavorite,
                          ),
                          _actionButton(
                            icon: Icons.share_rounded,
                            label: 'مشاركة',
                            color: AppColors.skyLight,
                            onTap: _sharePhoto,
                          ),
                          _actionButton(
                            icon: Icons.info_outline_rounded,
                            label: 'معلومات',
                            color: AppColors.mintLight,
                            onTap: _showPhotoInfo,
                          ),
                          _actionButton(
                            icon: Icons.delete_outline_rounded,
                            label: 'حذف',
                            color: Colors.red.shade300,
                            onTap: _deletePhoto,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
