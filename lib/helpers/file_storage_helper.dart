import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/file_upload_model.dart';

/// Helper class untuk menyimpan file yang diupload ke SharedPreferences.
/// File disimpan sebagai Base64 string dengan metadata terkait.
class FileStorageHelper {
  static const String _storageKey = 'uploaded_files';

  /// Simpan file baru ke penyimpanan lokal
  static Future<void> saveFile(FileUploadData fileData) async {
    final prefs = await SharedPreferences.getInstance();
    final existingFiles = await readAllFiles();
    existingFiles.add(fileData);

    final jsonList = existingFiles.map((f) => f.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(jsonList));
  }

  /// Baca semua file yang tersimpan
  static Future<List<FileUploadData>> readAllFiles() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList
        .map((json) => FileUploadData.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Hapus satu file berdasarkan ID
  static Future<void> deleteFile(String fileId) async {
    final prefs = await SharedPreferences.getInstance();
    final existingFiles = await readAllFiles();
    existingFiles.removeWhere((f) => f.id == fileId);

    final jsonList = existingFiles.map((f) => f.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(jsonList));
  }

  /// Hapus semua file yang tersimpan
  static Future<void> deleteAllFiles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  /// Mendapatkan jumlah file yang tersimpan
  static Future<int> getFileCount() async {
    final files = await readAllFiles();
    return files.length;
  }

  /// Mendapatkan total ukuran file yang tersimpan
  static Future<int> getTotalSize() async {
    final files = await readAllFiles();
    int total = 0;
    for (final f in files) {
      total += f.fileSize;
    }
    return total;
  }
}
