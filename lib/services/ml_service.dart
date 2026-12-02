import 'dart:math' as math;
import 'dart:ui';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../models/object_category.dart';
import '../models/person_group.dart';
import '../models/photo_item.dart';
import 'storage_service.dart';

/// خدمة التحليل الذكي للصور باستخدام ML Kit:
/// 1) كشف الوجوه وبناء بصمة هندسية لتجميع الوجوه المتشابهة في شخص واحد
/// 2) تصنيف محتوى الصورة إلى أشياء وفئات جاهزة
class MlService {
  MlService(this._storageService)
      : _faceDetector = FaceDetector(
          options: FaceDetectorOptions(
            enableLandmarks: true,
            enableContours: false,
            enableClassification: true,
            minFaceSize: 0.12,
            performanceMode: FaceDetectorMode.accurate,
          ),
        ),
        _imageLabeler = ImageLabeler(
          options: ImageLabelerOptions(confidenceThreshold: 0.55),
        );

  final StorageService _storageService;
  final FaceDetector _faceDetector;
  final ImageLabeler _imageLabeler;

  static const double _similarityThreshold = 0.935;

  /// تحليل صورة واحدة وحفظ نتائجها في Hive
  Future<PhotoItem> analyzePhoto(PhotoItem photo) async {
    if (photo.isAnalyzed) return photo;

    final inputImage = InputImage.fromFilePath(photo.filePath);

    List<Face> faces = [];
    List<ImageLabel> labels = [];

    try {
      faces = await _faceDetector.processImage(inputImage);
    } catch (_) {
      faces = [];
    }

    try {
      labels = await _imageLabeler.processImage(inputImage);
    } catch (_) {
      labels = [];
    }

    final rawLabels = labels.map((l) => l.label).toList();
    final arabicLabels = CategoryClassifier.translateLabels(rawLabels);
    final categories = CategoryClassifier.classify(
      rawLabels: rawLabels,
      faceCount: faces.length,
      filePath: photo.filePath,
      albumName: photo.albumName,
    );

    final matchedPersonIds = <String>[];
    final existingPeople = _storageService.getAllPeople();

    for (final face in faces) {
      final signature = _buildFaceSignature(face);
      if (signature.isEmpty) continue;

      final PersonGroup? matchedPerson = _findBestMatchingPerson(
        signature: signature,
        people: existingPeople,
      );

      if (matchedPerson != null) {
        if (!matchedPerson.photoIds.contains(photo.id)) {
          matchedPerson.photoIds = [...matchedPerson.photoIds, photo.id];
          matchedPerson.faceSignature = _blendSignatures(
            matchedPerson.faceSignature,
            signature,
            matchedPerson.photoIds.length,
          );
          await _storageService.savePerson(matchedPerson);
        }
        if (!matchedPersonIds.contains(matchedPerson.id)) {
          matchedPersonIds.add(matchedPerson.id);
        }
      } else {
        final newIndex = existingPeople.length + 1;
        final double centerX = photo.width > 0
            ? (face.boundingBox.center.dx / photo.width).clamp(0.1, 0.9)
            : 0.5;
        final double centerY = photo.height > 0
            ? (face.boundingBox.center.dy / photo.height).clamp(0.1, 0.9)
            : 0.4;

        final newPerson = PersonGroup(
          id: 'person_${DateTime.now().microsecondsSinceEpoch}_$newIndex',
          name: 'شخص $newIndex',
          avatarPhotoId: photo.id,
          avatarFilePath: photo.filePath,
          faceSignature: signature,
          photoIds: [photo.id],
          createdAt: DateTime.now(),
          faceCenterX: centerX,
          faceCenterY: centerY,
        );

        await _storageService.savePerson(newPerson);
        existingPeople.add(newPerson);
        matchedPersonIds.add(newPerson.id);
      }
    }

    final updated = photo.copyWith(
      labels: rawLabels,
      arabicLabels: arabicLabels,
      categories: categories,
      personIds: matchedPersonIds,
      isAnalyzed: true,
    );

    await _storageService.savePhoto(updated);
    return updated;
  }

  /// استخراج بصمة وجه هندسية مُطبَّعة من معالم الوجه في ML Kit
  List<double> _buildFaceSignature(Face face) {
    final Rect box = face.boundingBox;
    if (box.width <= 0 || box.height <= 0) return [];

    final leftEye = face.landmarks[FaceLandmarkType.leftEye]?.position;
    final rightEye = face.landmarks[FaceLandmarkType.rightEye]?.position;
    final nose = face.landmarks[FaceLandmarkType.noseBase]?.position;
    final mouthLeft = face.landmarks[FaceLandmarkType.mouthLeft]?.position;
    final mouthRight = face.landmarks[FaceLandmarkType.mouthRight]?.position;
    final mouthBottom = face.landmarks[FaceLandmarkType.mouthBottom]?.position;
    final leftCheek = face.landmarks[FaceLandmarkType.leftCheek]?.position;
    final rightCheek = face.landmarks[FaceLandmarkType.rightCheek]?.position;

    if (leftEye == null || rightEye == null || nose == null) {
      // بصمة احتياطية عندما لا تكون المعالم واضحة بالكامل
      return _l2Normalize([
        box.width / box.height,
        (face.headEulerAngleY ?? 0.0) / 45.0,
        (face.headEulerAngleZ ?? 0.0) / 45.0,
        face.smilingProbability ?? 0.5,
      ]);
    }

    final double interOcular = _dist(leftEye, rightEye);
    final double scale = interOcular > 4 ? interOcular : box.width * 0.45;

    final double eyeMidX = (leftEye.x + rightEye.x) / 2.0;
    final double eyeMidY = (leftEye.y + rightEye.y) / 2.0;

    final features = <double>[
      box.width / box.height,
      interOcular / box.width,
      _distCoords(eyeMidX, eyeMidY, nose.x.toDouble(), nose.y.toDouble()) /
          scale,
      _dist(leftEye, nose) / scale,
      _dist(rightEye, nose) / scale,
      (nose.x - eyeMidX) / scale,
      if (mouthLeft != null && mouthRight != null)
        _dist(mouthLeft, mouthRight) / scale
      else
        0.95,
      if (mouthBottom != null) _dist(nose, mouthBottom) / scale else 0.75,
      if (mouthBottom != null)
        _distCoords(
              eyeMidX,
              eyeMidY,
              mouthBottom.x.toDouble(),
              mouthBottom.y.toDouble(),
            ) /
            scale
      else
        1.45,
      if (leftCheek != null && rightCheek != null)
        _dist(leftCheek, rightCheek) / scale
      else
        1.7,
      if (leftCheek != null) _dist(leftCheek, nose) / scale else 0.9,
      if (rightCheek != null) _dist(rightCheek, nose) / scale else 0.9,
    ];

    return _l2Normalize(features);
  }

  PersonGroup? _findBestMatchingPerson({
    required List<double> signature,
    required List<PersonGroup> people,
  }) {
    PersonGroup? bestMatch;
    double bestSimilarity = -1.0;

    for (final person in people) {
      if (person.faceSignature.length != signature.length) continue;
      final similarity = _cosineSimilarity(signature, person.faceSignature);
      if (similarity >= _similarityThreshold && similarity > bestSimilarity) {
        bestSimilarity = similarity;
        bestMatch = person;
      }
    }

    return bestMatch;
  }

  List<double> _blendSignatures(
    List<double> current,
    List<double> incoming,
    int count,
  ) {
    if (current.length != incoming.length) return current;
    final weight = 1.0 / math.max(count, 2);
    final blended = <double>[
      for (int i = 0; i < current.length; i++)
        current[i] * (1.0 - weight) + incoming[i] * weight,
    ];
    return _l2Normalize(blended);
  }

  double _dist(math.Point<int> a, math.Point<int> b) {
    return _distCoords(
      a.x.toDouble(),
      a.y.toDouble(),
      b.x.toDouble(),
      b.y.toDouble(),
    );
  }

  double _distCoords(double x1, double y1, double x2, double y2) {
    final dx = x1 - x2;
    final dy = y1 - y2;
    return math.sqrt(dx * dx + dy * dy);
  }

  List<double> _l2Normalize(List<double> vector) {
    double sumSq = 0;
    for (final v in vector) {
      sumSq += v * v;
    }
    final norm = math.sqrt(sumSq);
    if (norm == 0) return vector;
    return vector.map((v) => v / norm).toList();
  }

  double _cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
    }
    return dot;
  }

  Future<void> dispose() async {
    await _faceDetector.close();
    await _imageLabeler.close();
  }
}
