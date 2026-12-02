import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/person_group.dart';
import '../models/photo_item.dart';

/// خدمة التخزين المحلي باستخدام Hive لحفظ نتائج التحليل والأشخاص والمفضلة
class StorageService {
  static const String photosBoxName = 'studio_photos_box';
  static const String peopleBoxName = 'studio_people_box';
  static const String settingsBoxName = 'studio_settings_box';
  static const String _themeKey = 'theme_mode';

  late Box<PhotoItem> _photosBox;
  late Box<PersonGroup> _peopleBox;
  late Box<dynamic> _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PhotoItemAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(PersonGroupAdapter());
    }

    _photosBox = await Hive.openBox<PhotoItem>(photosBoxName);
    _peopleBox = await Hive.openBox<PersonGroup>(peopleBoxName);
    _settingsBox = await Hive.openBox<dynamic>(settingsBoxName);
  }

  // --- عمليات الصور ---

  List<PhotoItem> getAllPhotos() {
    final list = _photosBox.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  PhotoItem? getPhoto(String id) => _photosBox.get(id);

  Future<void> savePhoto(PhotoItem photo) async {
    await _photosBox.put(photo.id, photo);
  }

  Future<void> deletePhoto(String id) async {
    await _photosBox.delete(id);

    // إزالة الصورة من جميع مجموعات الأشخاص المرتبطة بها
    for (final person in _peopleBox.values.toList()) {
      if (person.photoIds.contains(id)) {
        final updatedIds = List<String>.from(person.photoIds)..remove(id);
        if (updatedIds.isEmpty) {
          await _peopleBox.delete(person.id);
        } else {
          person.photoIds = updatedIds;
          await _peopleBox.put(person.id, person);
        }
      }
    }
  }

  Future<PhotoItem?> toggleFavorite(String id) async {
    final photo = _photosBox.get(id);
    if (photo == null) return null;
    photo.isFavorite = !photo.isFavorite;
    await _photosBox.put(id, photo);
    return photo;
  }

  // --- عمليات الأشخاص ---

  List<PersonGroup> getAllPeople() {
    final list = _peopleBox.values.toList();
    list.sort((a, b) => b.photoIds.length.compareTo(a.photoIds.length));
    return list;
  }

  PersonGroup? getPerson(String id) => _peopleBox.get(id);

  Future<void> savePerson(PersonGroup person) async {
    await _peopleBox.put(person.id, person);
  }

  Future<void> renamePerson(String personId, String newName) async {
    final person = _peopleBox.get(personId);
    if (person == null) return;
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    person.name = trimmed;
    await _peopleBox.put(personId, person);
  }

  // --- عمليات الإعدادات ---

  ThemeMode getThemeMode() {
    final value = _settingsBox.get(_themeKey, defaultValue: 'light') as String;
    return value == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _settingsBox.put(
      _themeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}
