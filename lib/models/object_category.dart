import 'package:flutter/material.dart';

/// التصنيفات الجاهزة لتبويب الأشياء في تطبيق استوديو
enum ObjectCategory {
  people(
    key: 'people',
    arabicName: 'أشخاص',
    icon: Icons.people_alt_rounded,
    startColor: Color(0xFF10B981),
    endColor: Color(0xFF0EA5E9),
  ),
  food(
    key: 'food',
    arabicName: 'طعام',
    icon: Icons.restaurant_rounded,
    startColor: Color(0xFF34D399),
    endColor: Color(0xFF10B981),
  ),
  cars(
    key: 'cars',
    arabicName: 'سيارات',
    icon: Icons.directions_car_rounded,
    startColor: Color(0xFF0EA5E9),
    endColor: Color(0xFF0284C7),
  ),
  animals(
    key: 'animals',
    arabicName: 'حيوانات',
    icon: Icons.pets_rounded,
    startColor: Color(0xFF2DD4BF),
    endColor: Color(0xFF0D9488),
  ),
  nature(
    key: 'nature',
    arabicName: 'طبيعة',
    icon: Icons.landscape_rounded,
    startColor: Color(0xFF10B981),
    endColor: Color(0xFF22C55E),
  ),
  documents(
    key: 'documents',
    arabicName: 'مستندات',
    icon: Icons.description_rounded,
    startColor: Color(0xFF38BDF8),
    endColor: Color(0xFF0EA5E9),
  ),
  screenshots(
    key: 'screenshots',
    arabicName: 'لقطات شاشة',
    icon: Icons.screenshot_rounded,
    startColor: Color(0xFF06B6D4),
    endColor: Color(0xFF14B8A6),
  );

  const ObjectCategory({
    required this.key,
    required this.arabicName,
    required this.icon,
    required this.startColor,
    required this.endColor,
  });

  final String key;
  final String arabicName;
  final IconData icon;
  final Color startColor;
  final Color endColor;

  static ObjectCategory? fromKey(String key) {
    for (final category in ObjectCategory.values) {
      if (category.key == key) return category;
    }
    return null;
  }
}

/// أدوات مساعدة لربط وسوم ML Kit بالتصنيفات العربية والبحث الذكي
class CategoryClassifier {
  static const Map<ObjectCategory, List<String>> _keywordsByCategory = {
    ObjectCategory.people: [
      'person',
      'people',
      'face',
      'selfie',
      'smile',
      'human',
      'portrait',
      'crowd',
      'man',
      'woman',
      'child',
      'baby',
      'boy',
      'girl',
      'hair',
      'skin',
      'beard',
    ],
    ObjectCategory.food: [
      'food',
      'dish',
      'cuisine',
      'meal',
      'fruit',
      'vegetable',
      'fast food',
      'pizza',
      'burger',
      'cake',
      'dessert',
      'coffee',
      'tea',
      'drink',
      'bread',
      'meat',
      'salad',
      'breakfast',
      'lunch',
      'dinner',
      'sweet',
      'baking',
      'snack',
      'ice cream',
      'soup',
      'pasta',
      'rice',
    ],
    ObjectCategory.cars: [
      'car',
      'vehicle',
      'automobile',
      'wheel',
      'tire',
      'motor vehicle',
      'sedan',
      'suv',
      'truck',
      'bus',
      'motorcycle',
      'bicycle',
      'van',
      'traffic',
      'road',
      'highway',
      'racing',
      'transport',
    ],
    ObjectCategory.animals: [
      'animal',
      'pet',
      'dog',
      'cat',
      'bird',
      'horse',
      'fish',
      'wildlife',
      'mammal',
      'insect',
      'butterfly',
      'lion',
      'tiger',
      'sheep',
      'cow',
      'goat',
      'camel',
      'rabbit',
      'duck',
      'chicken',
      'kitten',
      'puppy',
      'feather',
      'fur',
    ],
    ObjectCategory.nature: [
      'nature',
      'plant',
      'tree',
      'flower',
      'sky',
      'cloud',
      'mountain',
      'beach',
      'sea',
      'ocean',
      'water',
      'lake',
      'river',
      'forest',
      'grass',
      'garden',
      'sunset',
      'sunrise',
      'sun',
      'landscape',
      'desert',
      'sand',
      'park',
      'leaf',
      'snow',
      'rain',
    ],
    ObjectCategory.documents: [
      'document',
      'paper',
      'text',
      'book',
      'receipt',
      'invoice',
      'page',
      'letter',
      'newspaper',
      'magazine',
      'notebook',
      'handwriting',
      'font',
      'menu',
      'card',
      'poster',
      'sign',
      'whiteboard',
      'contract',
    ],
    ObjectCategory.screenshots: [
      'screenshot',
      'screen',
      'mobile phone',
      'smartphone',
      'display',
      'monitor',
      'computer',
      'software',
      'website',
      'gadget',
      'electronics',
      'interface',
      'app',
    ],
  };

  static const Map<String, String> _labelTranslations = {
    'person': 'شخص',
    'people': 'أشخاص',
    'face': 'وجه',
    'selfie': 'سيلفي',
    'smile': 'ابتسامة',
    'portrait': 'بورتريه',
    'child': 'طفل',
    'baby': 'رضيع',
    'food': 'طعام',
    'dish': 'طبق',
    'cuisine': 'مأكولات',
    'meal': 'وجبة',
    'fruit': 'فاكهة',
    'vegetable': 'خضار',
    'pizza': 'بيتزا',
    'burger': 'برغر',
    'cake': 'كيك',
    'dessert': 'حلويات',
    'coffee': 'قهوة',
    'tea': 'شاي',
    'drink': 'مشروب',
    'bread': 'خبز',
    'salad': 'سلطة',
    'car': 'سيارة',
    'vehicle': 'مركبة',
    'wheel': 'عجلة',
    'truck': 'شاحنة',
    'motorcycle': 'دراجة نارية',
    'bicycle': 'دراجة',
    'road': 'طريق',
    'animal': 'حيوان',
    'pet': 'حيوان أليف',
    'dog': 'كلب',
    'cat': 'قطة',
    'bird': 'طائر',
    'horse': 'حصان',
    'fish': 'سمك',
    'nature': 'طبيعة',
    'plant': 'نبات',
    'tree': 'شجرة',
    'flower': 'زهرة',
    'sky': 'سماء',
    'cloud': 'غيمة',
    'mountain': 'جبل',
    'beach': 'شاطئ',
    'sea': 'بحر',
    'water': 'ماء',
    'forest': 'غابة',
    'garden': 'حديقة',
    'sunset': 'غروب',
    'landscape': 'منظر طبيعي',
    'desert': 'صحراء',
    'document': 'مستند',
    'paper': 'ورقة',
    'text': 'نص',
    'book': 'كتاب',
    'receipt': 'فاتورة',
    'notebook': 'دفتر',
    'screenshot': 'لقطة شاشة',
    'screen': 'شاشة',
    'mobile phone': 'هاتف',
    'computer': 'حاسوب',
    'building': 'مبنى',
    'architecture': 'عمارة',
    'room': 'غرفة',
    'furniture': 'أثاث',
    'night': 'ليل',
    'light': 'إضاءة',
  };

  /// تصنيف الصورة بناءً على وسوم ML Kit وعدد الوجوه ومسار الصورة واسم الألبوم
  static List<String> classify({
    required List<String> rawLabels,
    required int faceCount,
    required String filePath,
    required String albumName,
  }) {
    final matched = <String>{};
    final lowerLabels = rawLabels.map((e) => e.toLowerCase()).toList();
    final lowerPath = filePath.toLowerCase();
    final lowerAlbum = albumName.toLowerCase();

    if (faceCount > 0) {
      matched.add(ObjectCategory.people.key);
    }

    if (lowerPath.contains('screenshot') ||
        lowerAlbum.contains('screenshot') ||
        lowerAlbum.contains('لقطات') ||
        lowerPath.contains('screen_shot')) {
      matched.add(ObjectCategory.screenshots.key);
    }

    if (lowerPath.contains('scan') ||
        lowerAlbum.contains('document') ||
        lowerAlbum.contains('مستند')) {
      matched.add(ObjectCategory.documents.key);
    }

    for (final entry in _keywordsByCategory.entries) {
      for (final label in lowerLabels) {
        if (entry.value.any((kw) => label.contains(kw))) {
          matched.add(entry.key.key);
          break;
        }
      }
    }

    return matched.toList();
  }

  /// ترجمة الوسوم الإنجليزية من ML Kit إلى وسوم عربية لتحسين البحث والعرض
  static List<String> translateLabels(List<String> rawLabels) {
    final translated = <String>{};
    for (final label in rawLabels) {
      final lower = label.toLowerCase().trim();
      if (_labelTranslations.containsKey(lower)) {
        translated.add(_labelTranslations[lower]!);
      } else {
        for (final entry in _labelTranslations.entries) {
          if (lower.contains(entry.key)) {
            translated.add(entry.value);
          }
        }
      }
    }
    return translated.toList();
  }
}
