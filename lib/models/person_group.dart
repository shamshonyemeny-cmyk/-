import 'package:hive_flutter/hive_flutter.dart';

/// نموذج الشخص المتعرف عليه من خلال بصمة الوجه
class PersonGroup {
  PersonGroup({
    required this.id,
    required this.name,
    required this.avatarPhotoId,
    required this.avatarFilePath,
    required this.faceSignature,
    required this.photoIds,
    required this.createdAt,
    this.faceCenterX = 0.5,
    this.faceCenterY = 0.4,
  });

  final String id;
  String name;
  final String avatarPhotoId;
  final String avatarFilePath;
  List<double> faceSignature;
  List<String> photoIds;
  final DateTime createdAt;

  /// مركز الوجه النسبي (0.0 - 1.0) لتركيز الصورة الدائرية على الوجه
  final double faceCenterX;
  final double faceCenterY;

  PersonGroup copyWith({
    String? id,
    String? name,
    String? avatarPhotoId,
    String? avatarFilePath,
    List<double>? faceSignature,
    List<String>? photoIds,
    DateTime? createdAt,
    double? faceCenterX,
    double? faceCenterY,
  }) {
    return PersonGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarPhotoId: avatarPhotoId ?? this.avatarPhotoId,
      avatarFilePath: avatarFilePath ?? this.avatarFilePath,
      faceSignature: faceSignature ?? List<double>.from(this.faceSignature),
      photoIds: photoIds ?? List<String>.from(this.photoIds),
      createdAt: createdAt ?? this.createdAt,
      faceCenterX: faceCenterX ?? this.faceCenterX,
      faceCenterY: faceCenterY ?? this.faceCenterY,
    );
  }
}

/// محول Hive اليدوي لنموذج PersonGroup
class PersonGroupAdapter extends TypeAdapter<PersonGroup> {
  @override
  final int typeId = 1;

  @override
  PersonGroup read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PersonGroup(
      id: fields[0] as String,
      name: fields[1] as String,
      avatarPhotoId: fields[2] as String,
      avatarFilePath: fields[3] as String,
      faceSignature: (fields[4] as List?)?.cast<double>() ?? const [],
      photoIds: (fields[5] as List?)?.cast<String>() ?? const [],
      createdAt: fields[6] as DateTime,
      faceCenterX: fields[7] as double? ?? 0.5,
      faceCenterY: fields[8] as double? ?? 0.4,
    );
  }

  @override
  void write(BinaryWriter writer, PersonGroup obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.avatarPhotoId)
      ..writeByte(3)
      ..write(obj.avatarFilePath)
      ..writeByte(4)
      ..write(obj.faceSignature)
      ..writeByte(5)
      ..write(obj.photoIds)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.faceCenterX)
      ..writeByte(8)
      ..write(obj.faceCenterY);
  }
}
