import 'package:hive_flutter/hive_flutter.dart';

/// نموذج الصورة المخزنة في قاعدة بيانات Hive
class PhotoItem {
  PhotoItem({
    required this.id,
    required this.filePath,
    required this.title,
    required this.createdAt,
    required this.width,
    required this.height,
    required this.fileSize,
    this.isFavorite = false,
    this.labels = const [],
    this.arabicLabels = const [],
    this.categories = const [],
    this.personIds = const [],
    this.isAnalyzed = false,
    this.albumName = '',
    this.networkUrl,
  });

  final String id;
  final String filePath;
  final String title;
  final DateTime createdAt;
  final int width;
  final int height;
  final int fileSize;
  bool isFavorite;
  List<String> labels;
  List<String> arabicLabels;
  List<String> categories;
  List<String> personIds;
  bool isAnalyzed;
  final String albumName;
  final String? networkUrl;

  PhotoItem copyWith({
    String? id,
    String? filePath,
    String? title,
    DateTime? createdAt,
    int? width,
    int? height,
    int? fileSize,
    bool? isFavorite,
    List<String>? labels,
    List<String>? arabicLabels,
    List<String>? categories,
    List<String>? personIds,
    bool? isAnalyzed,
    String? albumName,
    String? networkUrl,
  }) {
    return PhotoItem(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      width: width ?? this.width,
      height: height ?? this.height,
      fileSize: fileSize ?? this.fileSize,
      isFavorite: isFavorite ?? this.isFavorite,
      labels: labels ?? List<String>.from(this.labels),
      arabicLabels: arabicLabels ?? List<String>.from(this.arabicLabels),
      categories: categories ?? List<String>.from(this.categories),
      personIds: personIds ?? List<String>.from(this.personIds),
      isAnalyzed: isAnalyzed ?? this.isAnalyzed,
      albumName: albumName ?? this.albumName,
      networkUrl: networkUrl ?? this.networkUrl,
    );
  }

  /// نسبة العرض إلى الارتفاع لعرض الشبكة المتدرجة بشكل متناسق
  double get aspectRatio {
    if (width <= 0 || height <= 0) return 1.0;
    final ratio = width / height;
    return ratio.clamp(0.55, 1.85);
  }
}

/// محول Hive اليدوي لنموذج PhotoItem لتفادي الحاجة لتوليد الشيفرة
class PhotoItemAdapter extends TypeAdapter<PhotoItem> {
  @override
  final int typeId = 0;

  @override
  PhotoItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PhotoItem(
      id: fields[0] as String,
      filePath: fields[1] as String,
      title: fields[2] as String,
      createdAt: fields[3] as DateTime,
      width: fields[4] as int,
      height: fields[5] as int,
      fileSize: fields[6] as int,
      isFavorite: fields[7] as bool? ?? false,
      labels: (fields[8] as List?)?.cast<String>() ?? const [],
      arabicLabels: (fields[9] as List?)?.cast<String>() ?? const [],
      categories: (fields[10] as List?)?.cast<String>() ?? const [],
      personIds: (fields[11] as List?)?.cast<String>() ?? const [],
      isAnalyzed: fields[12] as bool? ?? false,
      albumName: fields[13] as String? ?? '',
      networkUrl: fields[14] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PhotoItem obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.filePath)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.width)
      ..writeByte(5)
      ..write(obj.height)
      ..writeByte(6)
      ..write(obj.fileSize)
      ..writeByte(7)
      ..write(obj.isFavorite)
      ..writeByte(8)
      ..write(obj.labels)
      ..writeByte(9)
      ..write(obj.arabicLabels)
      ..writeByte(10)
      ..write(obj.categories)
      ..writeByte(11)
      ..write(obj.personIds)
      ..writeByte(12)
      ..write(obj.isAnalyzed)
      ..writeByte(13)
      ..write(obj.albumName)
      ..writeByte(14)
      ..write(obj.networkUrl);
  }
}
