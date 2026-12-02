import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:image_picker/image_picker.dart';
import '../models/object_category.dart';
import '../models/person_group.dart';
import '../models/photo_item.dart';
import '../services/studio_controller.dart';
import '../services/theme_service.dart';
import '../widgets/analysis_banner.dart';
import '../widgets/category_filter_card.dart';
import '../widgets/person_circle_card.dart';
import '../widgets/photo_grid_item.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/smooth_page_route.dart';
import '../widgets/studio_logo.dart';
import 'person_photos_screen.dart';
import 'photo_detail_screen.dart';

/// الشاشة الرئيسية لتطبيق استوديو وتحتوي على البحث و 3 تبويبات: الكل، الأشخاص، الأشياء
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.themeService,
  });

  final StudioController controller;
  final ThemeService themeService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTabIndex = 0;

  Future<void> _showRenamePersonDialog(PersonGroup person) async {
    final textController = TextEditingController(text: person.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسمية الشخص'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'مثال: أحمد، سارة، العائلة...',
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
      await widget.controller.renamePerson(person.id, newName);
    }
  }

  void _showPickImageSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'إضافة وتحليل صورة جديدة',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.mintSoft,
                  child: Icon(
                    Icons.collections_rounded,
                    color: AppColors.mintGreen,
                  ),
                ),
                title: const Text('اختيار عدة صور (بدون صلاحية كاملة)'),
                subtitle: const Text('عبر منتقي النظام التجريبي'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await widget.controller.pickTrialPhotosWithoutPermission();
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.mintSoft,
                  child: Icon(
                    Icons.photo_library_rounded,
                    color: AppColors.mintGreen,
                  ),
                ),
                title: const Text('اختيار صورة واحدة من المعرض'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await widget.controller
                      .addImageFromPicker(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.skySoft,
                  child: Icon(
                    Icons.camera_alt_rounded,
                    color: AppColors.skyBlue,
                  ),
                ),
                title: const Text('التقاط بالكاميرا'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await widget.controller
                      .addImageFromPicker(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPhotoDetail(
    List<PhotoItem> list,
    int index,
    String heroPrefix,
  ) {
    Navigator.of(context).push(
      SmoothPageRoute(
        builder: (_) => PhotoDetailScreen(
          photos: list,
          initialIndex: index,
          controller: widget.controller,
          heroPrefix: heroPrefix,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([widget.controller, widget.themeService]),
      builder: (context, _) {
        final ctrl = widget.controller;
        final isDark = widget.themeService.isDarkMode;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // الشريط العلوي ومربع البحث
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const StudioLogo(size: 42, showText: true),
                          const Spacer(),
                          // زر إضافة صورة بـ image_picker
                          IconButton(
                            tooltip: 'إضافة صورة',
                            onPressed: _showPickImageSheet,
                            icon: const Icon(Icons.add_a_photo_rounded),
                          ),
                          // زر تحديث يعيد فحص الصور الجديدة
                          IconButton(
                            tooltip: 'تحديث وفحص الصور الجديدة',
                            onPressed: ctrl.isAnalyzing
                                ? null
                                : () => ctrl.refreshGallery(),
                            icon: ctrl.isAnalyzing
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded),
                          ),
                          // زر الوضع الليلي والفاتح
                          IconButton(
                            tooltip: isDark ? 'الوضع الفاتح' : 'الوضع الليلي',
                            onPressed: () => widget.themeService.toggleTheme(),
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SearchBarWidget(
                        query: ctrl.searchQuery,
                        favoritesOnly: ctrl.favoritesOnly,
                        onQueryChanged: ctrl.setSearchQuery,
                        onToggleFavorites: ctrl.toggleFavoritesOnly,
                      ),
                      if (ctrl.isTrialMode)
                        _buildTrialModeBanner(ctrl, isDark),
                      if (ctrl.isAnalyzing)
                        AnalysisBanner(
                          current: ctrl.analyzedProgress,
                          total: ctrl.analyzedTotal,
                        ),
                    ],
                  ),
                ),
                // محتوى التبويبات مع انميشن انتقال ناعم
                Expanded(
                  child: !ctrl.canBrowsePhotos
                      ? _buildPermissionState(ctrl)
                      : ctrl.isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.mintGreen,
                              ),
                            )
                          : AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              child: _buildCurrentTab(ctrl),
                            ),
                ),
              ],
            ),
          ),
          floatingActionButton: ctrl.isTrialMode
              ? FloatingActionButton.extended(
                  onPressed: ctrl.pickTrialPhotosWithoutPermission,
                  backgroundColor: AppColors.mintGreen,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add_photo_alternate_rounded),
                  label: const Text('اختيار صور (تجريبي)'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentTabIndex,
            onDestinationSelected: (index) {
              setState(() => _currentTabIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.grid_view_rounded),
                selectedIcon: Icon(Icons.grid_view_rounded),
                label: 'الكل',
              ),
              NavigationDestination(
                icon: Icon(Icons.face_retouching_natural_rounded),
                selectedIcon: Icon(Icons.face_rounded),
                label: 'الأشخاص',
              ),
              NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category_rounded),
                label: 'الأشياء',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCurrentTab(StudioController ctrl) {
    switch (_currentTabIndex) {
      case 0:
        return _buildAllPhotosTab(ctrl);
      case 1:
        return _buildPeopleTab(ctrl);
      case 2:
        return _buildObjectsTab(ctrl);
      default:
        return _buildAllPhotosTab(ctrl);
    }
  }

  /// التبويب 1: الكل — كل صور الجهاز على شكل شبكة متدرجة Grid
  Widget _buildAllPhotosTab(StudioController ctrl) {
    final photos = ctrl.filteredPhotos;
    if (photos.isEmpty) {
      return _buildEmptyMessage(
        key: const ValueKey('all_empty'),
        icon: Icons.photo_library_outlined,
        title: ctrl.searchQuery.isNotEmpty || ctrl.favoritesOnly
            ? 'لا توجد صور مطابقة للبحث'
            : 'لا توجد صور على الجهاز بعد',
        subtitle: 'اضغط على زر التحديث أو أضف صورة جديدة للبدء',
      );
    }

    return RefreshIndicator(
      key: const ValueKey('all_tab'),
      color: AppColors.mintGreen,
      onRefresh: ctrl.refreshGallery,
      child: MasonryGridView.count(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        itemCount: photos.length,
        itemBuilder: (context, index) {
          final photo = photos[index];
          return PhotoGridItem(
            photo: photo,
            heroPrefix: 'all',
            onFavoriteTap: () => ctrl.toggleFavorite(photo.id),
            onTap: () => _openPhotoDetail(photos, index, 'all'),
          );
        },
      ),
    );
  }

  /// التبويب 2: الأشخاص — دائرة لكل شخص، الضغط يفتح صوره، والضغط المطول يعدل اسمه
  Widget _buildPeopleTab(StudioController ctrl) {
    final people = ctrl.filteredPeople;
    if (people.isEmpty) {
      return _buildEmptyMessage(
        key: const ValueKey('people_empty'),
        icon: Icons.face_rounded,
        title: 'لم يتم اكتشاف أشخاص بعد',
        subtitle:
            'سيقوم التطبيق بتجميع الوجوه المتشابهة تلقائياً فور توفر صور تحتوي على وجوه',
      );
    }

    return GridView.builder(
      key: const ValueKey('people_tab'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 18,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: people.length,
      itemBuilder: (context, index) {
        final person = people[index];
        return PersonCircleCard(
          person: person,
          onLongPress: () => _showRenamePersonDialog(person),
          onTap: () {
            Navigator.of(context).push(
              SmoothPageRoute(
                builder: (_) => PersonPhotosScreen(
                  person: person,
                  controller: ctrl,
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// التبويب 3: الأشياء — الفلاتر الجاهزة السبعة وعرض الصور المصنفة
  Widget _buildObjectsTab(StudioController ctrl) {
    final selected = ctrl.selectedCategory;
    final selectedPhotos =
        selected != null ? ctrl.photosForCategory(selected) : <PhotoItem>[];

    return CustomScrollView(
      key: const ValueKey('objects_tab'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.15,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final category = ObjectCategory.values[index];
                final catPhotos = ctrl.photosForCategory(category);
                return CategoryFilterCard(
                  category: category,
                  count: catPhotos.length,
                  previewPhoto: catPhotos.isNotEmpty ? catPhotos.first : null,
                  isSelected: selected == category,
                  onTap: () {
                    ctrl.selectCategory(selected == category ? null : category);
                  },
                );
              },
              childCount: ObjectCategory.values.length,
            ),
          ),
        ),
        if (selected != null) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(
                children: [
                  Icon(selected.icon, color: selected.startColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'صور ${selected.arabicName} (${selectedPhotos.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => ctrl.selectCategory(null),
                    child: const Text('إلغاء الفلتر'),
                  ),
                ],
              ),
            ),
          ),
          if (selectedPhotos.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyMessage(
                icon: selected.icon,
                title: 'لا توجد صور في تصنيف ${selected.arabicName}',
                subtitle: 'جرب تحديث المعرض أو اختيار تصنيف آخر',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverMasonryGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childCount: selectedPhotos.length,
                itemBuilder: (context, index) {
                  final photo = selectedPhotos[index];
                  return PhotoGridItem(
                    photo: photo,
                    heroPrefix: 'cat_${selected.key}',
                    onFavoriteTap: () => ctrl.toggleFavorite(photo.id),
                    onTap: () => _openPhotoDetail(
                      selectedPhotos,
                      index,
                      'cat_${selected.key}',
                    ),
                  );
                },
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildTrialModeBanner(StudioController ctrl, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColors.skyBlue.withOpacity(isDark ? 0.18 : 0.10),
        border: Border.all(color: AppColors.skyBlue.withOpacity(0.28)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.science_outlined,
            size: 18,
            color: AppColors.skyBlue,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'وضع التجربة: صور مختارة بدون صلاحية كاملة',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: ctrl.requestPermissionAgain,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('منح الصلاحية', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionState(StudioController ctrl) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.mintGreen.withOpacity(0.18),
                    AppColors.skyBlue.withOpacity(0.18),
                  ],
                ),
              ),
              child: const Icon(
                Icons.photo_library_rounded,
                size: 54,
                color: AppColors.mintGreen,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'نحتاج صلاحية الوصول إلى صورك',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'يستخدم تطبيق استوديو الذكاء الاصطناعي محلياً على جهازك لفرز الصور حسب الأشخاص والأشياء دون رفعها للإنترنت.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: ctrl.requestPermissionAgain,
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text('منح الصلاحية الآن'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: ctrl.pickTrialPhotosWithoutPermission,
                icon: const Icon(Icons.science_outlined),
                label: const Text('زر تجريبي: اختيار صور بدون صلاحية كاملة'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyMessage({
    Key? key,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      key: key,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 58, color: AppColors.skyBlue.withOpacity(0.65)),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
