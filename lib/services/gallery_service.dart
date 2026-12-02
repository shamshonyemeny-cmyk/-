import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import '../models/photo_item.dart';

/// خدمة الوصول إلى صور الجهاز عبر photo_manager والتقاط/استيراد الصور عبر image_picker
class GalleryService {
  final ImagePicker _imagePicker = ImagePicker();

  /// طلب صلاحية الوصول للصور عند أول تشغيل (صور فقط بدون اشتراط صلاحية الفيديو)
  Future<bool> requestGalleryPermission() async {
    final PermissionState state = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        iosAccessLevel: IosAccessLevel.readWrite,
        androidPermission: AndroidPermission(
          type: RequestType.image,
          mediaLocation: false,
        ),
      ),
    );
    return state.hasAccess;
  }

  Future<void> openAppSettings() async {
    await PhotoManager.openSetting();
  }

  /// سحب صور الجهاز وتحويلها إلى نماذج PhotoItem مع الاستفادة من السجلات المخزنة مسبقاً
  Future<List<PhotoItem>> fetchDevicePhotos({
    required PhotoItem? Function(String id) findExisting,
    int pageSize = 250,
  }) async {
    final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      hasAll: true,
      filterOption: FilterOptionGroup(
        orders: [
          const OrderOption(
            type: OrderOptionType.createDate,
            asc: false,
          ),
        ],
      ),
    );

    if (albums.isEmpty) return [];

    final AssetPathEntity recentAlbum = albums.first;
    final List<AssetEntity> entities = await recentAlbum.getAssetListPaged(
      page: 0,
      size: pageSize,
    );

    final List<PhotoItem> items = [];

    for (final entity in entities) {
      final existing = findExisting(entity.id);
      if (existing != null && File(existing.filePath).existsSync()) {
        items.add(existing);
        continue;
      }

      final File? file = await entity.file;
      if (file == null || !file.existsSync()) continue;

      final String title = await entity.titleAsync;
      final int fileSize = await file.length();

      items.add(
        PhotoItem(
          id: entity.id,
          filePath: file.path,
          title: title.isEmpty ? 'صورة' : title,
          createdAt: entity.createDateTime,
          width: entity.width,
          height: entity.height,
          fileSize: fileSize,
          albumName: entity.relativePath ?? recentAlbum.name,
        ),
      );
    }

    return items;
  }

  /// اختيار صورة أو التقاطها عبر image_picker
  Future<PhotoItem?> pickImage(ImageSource source) async {
    final XFile? picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 95,
    );
    if (picked == null) return null;

    return _xFileToPhotoItem(
      picked,
      albumName: source == ImageSource.camera ? 'الكاميرا' : 'مستوردة',
    );
  }

  /// اختيار عدة صور من منتقي النظام بدون الحاجة لصلاحية المعرض الكاملة
  Future<List<PhotoItem>> pickMultipleImages() async {
    final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
      imageQuality: 95,
    );
    if (pickedFiles.isEmpty) return [];

    final List<PhotoItem> items = [];
    for (int i = 0; i < pickedFiles.length; i++) {
      final item = await _xFileToPhotoItem(
        pickedFiles[i],
        albumName: 'اختيار تجريبي',
        uniqueOffset: i,
      );
      if (item != null) items.add(item);
    }
    return items;
  }

  Future<PhotoItem?> _xFileToPhotoItem(
    XFile picked, {
    required String albumName,
    int uniqueOffset = 0,
  }) async {
    final file = File(picked.path);
    if (!file.existsSync()) return null;

    final int size = await file.length();
    final String id =
        'picked_${DateTime.now().microsecondsSinceEpoch}_$uniqueOffset';

    return PhotoItem(
      id: id,
      filePath: file.path,
      title: picked.name.isEmpty ? 'صورة' : picked.name,
      createdAt: DateTime.now(),
      width: 1080,
      height: 1350,
      fileSize: size,
      albumName: albumName,
    );
  }

  /// حذف الصورة من الجهاز عبر photo_manager أو حذف الملف المستورد محلياً
  Future<bool> deletePhotoFromDevice(PhotoItem photo) async {
    try {
      if (!photo.id.startsWith('picked_')) {
        final result = await PhotoManager.editor.deleteWithIds([photo.id]);
        if (result.isNotEmpty) return true;
      }
      final file = File(photo.filePath);
      if (file.existsSync()) {
        await file.delete();
        return true;
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
