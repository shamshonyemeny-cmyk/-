import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/person_group.dart';
import '../services/studio_controller.dart';
import '../services/theme_service.dart';
import '../widgets/photo_grid_item.dart';
import '../widgets/smooth_page_route.dart';
import 'photo_detail_screen.dart';

/// شاشة عرض جميع صور شخص محدد مع إمكانية تعديل اسمه
class PersonPhotosScreen extends StatelessWidget {
  const PersonPhotosScreen({
    super.key,
    required this.person,
    required this.controller,
  });

  final PersonGroup person;
  final StudioController controller;

  Future<void> _showRenameDialog(
    BuildContext context,
    PersonGroup currentPerson,
  ) async {
    final textController = TextEditingController(text: currentPerson.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل اسم الشخص'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'أدخل اسم الشخص...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, textController.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty) {
      await controller.renamePerson(currentPerson.id, newName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final currentPerson = controller.people.firstWhere(
          (p) => p.id == person.id,
          orElse: () => person,
        );
        final photos = controller.photosForPerson(currentPerson);
        final alignX = (currentPerson.faceCenterX * 2 - 1).clamp(-0.7, 0.7);
        final alignY = (currentPerson.faceCenterY * 2 - 1).clamp(-0.7, 0.7);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              currentPerson.name,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: 'تعديل الاسم',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _showRenameDialog(context, currentPerson),
              ),
            ],
          ),
          body: Column(
            children: [
              // رأس الصفحة الدائري للشخص
              GestureDetector(
                onLongPress: () => _showRenameDialog(context, currentPerson),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.mintGreen.withOpacity(0.14),
                        AppColors.skyBlue.withOpacity(0.14),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.brandGradient,
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          child: ClipOval(
                            child: SizedBox(
                              width: 60,
                              height: 60,
                              child: Image.file(
                                File(currentPerson.avatarFilePath),
                                fit: BoxFit.cover,
                                alignment: Alignment(alignX, alignY),
                                cacheWidth: 200,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentPerson.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${photos.length} صورة • اضغط على القلم لتعديل الاسم',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: photos.isEmpty
                    ? const Center(
                        child: Text('لا توجد صور لهذا الشخص حالياً'),
                      )
                    : MasonryGridView.count(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        itemCount: photos.length,
                        itemBuilder: (context, index) {
                          final item = photos[index];
                          return PhotoGridItem(
                            photo: item,
                            heroPrefix: 'person_${currentPerson.id}',
                            onFavoriteTap: () =>
                                controller.toggleFavorite(item.id),
                            onTap: () {
                              Navigator.of(context).push(
                                SmoothPageRoute(
                                  builder: (_) => PhotoDetailScreen(
                                    photos: photos,
                                    initialIndex: index,
                                    controller: controller,
                                    heroPrefix: 'person_${currentPerson.id}',
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
