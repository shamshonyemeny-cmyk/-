import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/object_category.dart';
import '../models/person_group.dart';
import '../models/photo_item.dart';
import 'gallery_service.dart';
import 'ml_service.dart';
import 'storage_service.dart';

/// وحدة التحكم الرئيسية لحالة المعرض والبحث والتحليل الذكي
class StudioController extends ChangeNotifier {
  StudioController({
    required StorageService storageService,
    required GalleryService galleryService,
    required MlService mlService,
  })  : _storage = storageService,
        _gallery = galleryService,
        _ml = mlService;

  final StorageService _storage;
  final GalleryService _gallery;
  final MlService _ml;

  List<PhotoItem> _photos = [];
  List<PersonGroup> _people = [];

  bool _hasPermission = false;
  bool _isLoading = true;
  bool _isAnalyzing = false;
  bool _favoritesOnly = false;
  int _analyzedProgress = 0;
  int _analyzedTotal = 0;
  String _searchQuery = '';
  ObjectCategory? _selectedCategory;

  List<PhotoItem> get allPhotos => _photos;
  List<PersonGroup> get people => _people;
  bool get hasPermission => _hasPermission;
  bool get canBrowsePhotos => _hasPermission || _photos.isNotEmpty;
  bool get isTrialMode => !_hasPermission && _photos.isNotEmpty;
  bool get isLoading => _isLoading;
  bool get isAnalyzing => _isAnalyzing;
  bool get favoritesOnly => _favoritesOnly;
  int get analyzedProgress => _analyzedProgress;
  int get analyzedTotal => _analyzedTotal;
  String get searchQuery => _searchQuery;
  ObjectCategory? get selectedCategory => _selectedCategory;

  /// الصور المفلترة حسب مربع البحث والمفضلة
  List<PhotoItem> get filteredPhotos {
    Iterable<PhotoItem> list = _photos;

    if (_favoritesOnly) {
      list = list.where((p) => p.isFavorite);
    }

    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      final matchingPersonIds = _people
          .where((person) => person.name.toLowerCase().contains(query))
          .map((person) => person.id)
          .toSet();

      list = list.where((photo) {
        final matchesPerson =
            photo.personIds.any((pid) => matchingPersonIds.contains(pid));
        final matchesArabicLabel =
            photo.arabicLabels.any((l) => l.toLowerCase().contains(query));
        final matchesRawLabel =
            photo.labels.any((l) => l.toLowerCase().contains(query));
        final matchesCategory = photo.categories.any((catKey) {
          final cat = ObjectCategory.fromKey(catKey);
          return cat != null && cat.arabicName.toLowerCase().contains(query);
        });
        final matchesTitle = photo.title.toLowerCase().contains(query);

        return matchesPerson ||
            matchesArabicLabel ||
            matchesRawLabel ||
            matchesCategory ||
            matchesTitle;
      });
    }

    return list.toList();
  }

  /// الأشخاص المفلترون حسب البحث
  List<PersonGroup> get filteredPeople {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _people;
    return _people
        .where((p) => p.name.toLowerCase().contains(query))
        .toList();
  }

  /// صور تصنيف محدد في تبويب الأشياء
  List<PhotoItem> photosForCategory(ObjectCategory category) {
    return filteredPhotos
        .where((p) => p.categories.contains(category.key))
        .toList();
  }

  /// صور شخص محدد
  List<PhotoItem> photosForPerson(PersonGroup person) {
    final idSet = person.photoIds.toSet();
    return _photos
        .where((p) => idSet.contains(p.id) || p.personIds.contains(person.id))
        .toList();
  }

  /// أسماء الأشخاص الظاهرين في صورة معينة
  List<PersonGroup> peopleInPhoto(PhotoItem photo) {
    final idSet = photo.personIds.toSet();
    return _people.where((p) => idSet.contains(p.id)).toList();
  }

  /// التهيئة الأولية: طلب الصلاحية وسحب الصور ثم تحليل الجديدة فقط
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _photos = _storage.getAllPhotos();
    _people = _storage.getAllPeople();

    _hasPermission = await _gallery.requestGalleryPermission();
    if (_hasPermission) {
      await refreshGallery();
    } else {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> requestPermissionAgain() async {
    _hasPermission = await _gallery.requestGalleryPermission();
    if (_hasPermission) {
      await refreshGallery();
    } else {
      await _gallery.openAppSettings();
    }
    notifyListeners();
  }

  /// زر التحديث: يعيد فحص الجهاز للصور الجديدة ويحلل غير المحللة فقط
  Future<void> refreshGallery() async {
    _isLoading = _photos.isEmpty;
    notifyListeners();

    final fetched = _hasPermission
        ? await _gallery.fetchDevicePhotos(findExisting: _storage.getPhoto)
        : <PhotoItem>[];

    // الحفاظ على الصور المستوردة عبر image_picker والمخزنة في Hive
    final pickedPhotos = _storage
        .getAllPhotos()
        .where((p) => p.id.startsWith('picked_'))
        .toList();

    final mergedMap = <String, PhotoItem>{};
    for (final p in [...fetched, ...pickedPhotos]) {
      mergedMap[p.id] = p;
      if (_storage.getPhoto(p.id) == null) {
        await _storage.savePhoto(p);
      }
    }

    _photos = mergedMap.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _people = _storage.getAllPeople();
    _isLoading = false;
    notifyListeners();

    await _analyzePendingPhotos();
  }

  Future<void> _analyzePendingPhotos() async {
    if (_isAnalyzing) return;
    final pending = _photos.where((p) => !p.isAnalyzed).toList();
    if (pending.isEmpty) return;

    _isAnalyzing = true;
    _analyzedProgress = 0;
    _analyzedTotal = pending.length;
    notifyListeners();

    for (final photo in pending) {
      final analyzed = await _ml.analyzePhoto(photo);
      final idx = _photos.indexWhere((p) => p.id == analyzed.id);
      if (idx != -1) {
        _photos[idx] = analyzed;
      }
      _people = _storage.getAllPeople();
      _analyzedProgress++;
      notifyListeners();
    }

    _isAnalyzing = false;
    notifyListeners();
  }

  /// استيراد أو التقاط صورة عبر image_picker وتحليلها فوراً
  Future<PhotoItem?> addImageFromPicker(ImageSource source) async {
    final item = await _gallery.pickImage(source);
    if (item == null) return null;

    await _storage.savePhoto(item);
    _photos = [item, ..._photos];
    notifyListeners();

    final analyzed = await _ml.analyzePhoto(item);
    final idx = _photos.indexWhere((p) => p.id == analyzed.id);
    if (idx != -1) {
      _photos[idx] = analyzed;
    }
    _people = _storage.getAllPeople();
    notifyListeners();
    return analyzed;
  }

  /// اختيار عدة صور بشكل تجريبي عبر منتقي النظام بدون الحاجة لصلاحية كاملة
  Future<int> pickTrialPhotosWithoutPermission() async {
    final items = await _gallery.pickMultipleImages();
    if (items.isEmpty) return 0;

    for (final item in items) {
      await _storage.savePhoto(item);
    }

    _photos = [...items, ..._photos]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();

    await _analyzePendingPhotos();
    return items.length;
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void selectCategory(ObjectCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> toggleFavorite(String photoId) async {
    final updated = await _storage.toggleFavorite(photoId);
    if (updated == null) return;
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx != -1) {
      _photos[idx] = updated;
      notifyListeners();
    }
  }

  Future<bool> deletePhoto(PhotoItem photo) async {
    final deleted = await _gallery.deletePhotoFromDevice(photo);
    if (!deleted) return false;

    await _storage.deletePhoto(photo.id);
    _photos.removeWhere((p) => p.id == photo.id);
    _people = _storage.getAllPeople();
    notifyListeners();
    return true;
  }

  Future<void> renamePerson(String personId, String newName) async {
    await _storage.renamePerson(personId, newName);
    _people = _storage.getAllPeople();
    notifyListeners();
  }
}
