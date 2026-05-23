import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/photo.dart';

class GalleryStorage {
  static const String _deletedKey = 'deleted_photo_ids';
  static const String _savedKey = 'saved_photos';

  // Simpan ID foto yang dihapus
  static Future<void> deletePhoto(String photoId) async {
    final prefs = await SharedPreferences.getInstance();
    final deleted = prefs.getStringList(_deletedKey) ?? [];
    if (!deleted.contains(photoId)) {
      deleted.add(photoId);
      await prefs.setStringList(_deletedKey, deleted);
    }
  }

  // Pulihkan foto yang dihapus
  static Future<void> restorePhoto(String photoId) async {
    final prefs = await SharedPreferences.getInstance();
    final deleted = prefs.getStringList(_deletedKey) ?? [];
    deleted.remove(photoId);
    await prefs.setStringList(_deletedKey, deleted);
  }

  // Cek apakah foto sudah dihapus
  static Future<bool> isDeleted(String photoId) async {
    final prefs = await SharedPreferences.getInstance();
    final deleted = prefs.getStringList(_deletedKey) ?? [];
    return deleted.contains(photoId);
  }

  // Ambil semua ID yang dihapus
  static Future<Set<String>> getDeletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final deleted = prefs.getStringList(_deletedKey) ?? [];
    return deleted.toSet();
  }

  // Hapus permanen semua data (reset)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_deletedKey);
    await prefs.remove(_savedKey);
  }

  // Simpan foto ke cache lokal
  static Future<void> cachePhotos(List<Photo> photos) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = photos.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_savedKey, jsonList);
  }

  // Ambil foto dari cache
  static Future<List<Photo>> getCachedPhotos() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_savedKey) ?? [];
    return jsonList.map((j) => Photo.fromJson(jsonDecode(j))).toList();
  }
}
