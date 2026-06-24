import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/file_upload_model.dart';
import '../helpers/file_storage_helper.dart';

/// ViewModel untuk halaman File Upload.
/// Mengelola upload dari file, galeri, dan kamera (+ kompresi gambar).
class FileUploadViewModel extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();

  List<FileUploadData> fileList = [];
  bool isLoading = false;
  String errorMessage = '';
  String successMessage = '';

  // ─────────────────────────────────────────────────────────────────────────
  //  LOAD — Ambil semua file dari SharedPreferences
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> loadFiles() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      fileList = await FileStorageHelper.readAllFiles();
    } catch (e) {
      errorMessage = 'Gagal memuat file: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  UPLOAD FILE — Pilih file dari galeri (gambar)
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> pickFromGallery() async {
    isLoading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85, // kompresi ringan untuk galeri
      );

      if (image == null) {
        isLoading = false;
        notifyListeners();
        return;
      }

      await _processAndSaveFile(image, 'gallery');
    } catch (e) {
      errorMessage = 'Gagal mengambil gambar dari galeri: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  UPLOAD KAMERA — Ambil foto dari kamera + kompresi
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> captureFromCamera() async {
    isLoading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 60, // kompresi lebih tinggi untuk kamera
        maxWidth: 1280, // resize max width
        maxHeight: 960, // resize max height
      );

      if (photo == null) {
        isLoading = false;
        notifyListeners();
        return;
      }

      await _processAndSaveFile(photo, 'camera');
    } catch (e) {
      errorMessage = 'Gagal mengambil foto dari kamera: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  UPLOAD FILE GENERIC — Pilih file dari device (dokumen, dll)
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> pickFile() async {
    isLoading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      // Menggunakan image_picker untuk memilih gambar saja
      // Untuk file generik, kita gunakan pickImage dari galeri
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (file == null) {
        isLoading = false;
        notifyListeners();
        return;
      }

      await _processAndSaveFile(file, 'file');
    } catch (e) {
      errorMessage = 'Gagal memilih file: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  PROSES DAN SIMPAN FILE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _processAndSaveFile(XFile xFile, String source) async {
    try {
      // Baca file sebagai bytes
      final Uint8List bytes = await xFile.readAsBytes();

      // Konversi ke Base64
      final String base64String = base64Encode(bytes);

      // Ambil informasi file
      final String fileName = xFile.name;
      final String ext = fileName.contains('.')
          ? fileName.split('.').last.toLowerCase()
          : 'unknown';
      final int fileSize = bytes.length;

      // Buat ID unik
      final String id = DateTime.now().millisecondsSinceEpoch.toString();

      // Buat data file
      final fileData = FileUploadData(
        id: id,
        fileName: fileName,
        fileExtension: ext,
        fileSize: fileSize,
        source: source,
        base64Data: base64String,
        createdAt: _formatDate(DateTime.now()),
      );

      // Simpan ke SharedPreferences
      await FileStorageHelper.saveFile(fileData);
      successMessage = 'File "$fileName" berhasil diupload & disimpan! ✅';

      // Refresh list
      await loadFiles();
    } catch (e) {
      errorMessage = 'Gagal memproses file: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  DELETE — Hapus satu file
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> deleteFile(String fileId) async {
    isLoading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      await FileStorageHelper.deleteFile(fileId);
      successMessage = 'File berhasil dihapus! 🗑️';
      await loadFiles();
    } catch (e) {
      errorMessage = 'Gagal menghapus file: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  DELETE ALL — Hapus semua file
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> deleteAllFiles() async {
    isLoading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      await FileStorageHelper.deleteAllFiles();
      successMessage = 'Semua file berhasil dihapus! 🗑️';
      await loadFiles();
    } catch (e) {
      errorMessage = 'Gagal menghapus semua file: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  HELPER — Format tanggal
  // ─────────────────────────────────────────────────────────────────────────
  String _formatDate(DateTime dt) {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month]} ${dt.year}, $hour:$minute';
  }

  /// Mendapatkan total ukuran semua file (formatted)
  String get totalSizeFormatted {
    int total = 0;
    for (final f in fileList) {
      total += f.fileSize;
    }
    if (total < 1024) return '$total B';
    if (total < 1024 * 1024) {
      return '${(total / 1024).toStringAsFixed(1)} KB';
    }
    return '${(total / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  void clearMessages() {
    errorMessage = '';
    successMessage = '';
    notifyListeners();
  }
}
