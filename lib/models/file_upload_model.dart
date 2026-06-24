/// Model data untuk file yang diupload.
/// File disimpan sebagai Base64 string di SharedPreferences.
class FileUploadData {
  final String id; // unique identifier (timestamp-based)
  final String fileName;
  final String fileExtension;
  final int fileSize; // ukuran file dalam bytes
  final String source; // 'gallery', 'camera', 'file'
  final String base64Data; // data file dalam Base64
  final String createdAt;
  final int? width; // lebar gambar (opsional)
  final int? height; // tinggi gambar (opsional)

  FileUploadData({
    required this.id,
    required this.fileName,
    required this.fileExtension,
    required this.fileSize,
    required this.source,
    required this.base64Data,
    required this.createdAt,
    this.width,
    this.height,
  });

  /// Mendapatkan ukuran file dalam format yang mudah dibaca
  String get fileSizeFormatted {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  /// Cek apakah file adalah gambar
  bool get isImage {
    final ext = fileExtension.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'].contains(ext);
  }

  /// Mendapatkan icon sesuai tipe file
  String get fileTypeLabel {
    switch (source) {
      case 'camera':
        return '📷 Kamera';
      case 'gallery':
        return '🖼️ Galeri';
      case 'file':
        return '📁 File';
      default:
        return '📄 Unknown';
    }
  }

  /// Konversi ke JSON Map untuk disimpan di SharedPreferences
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'fileExtension': fileExtension,
      'fileSize': fileSize,
      'source': source,
      'base64Data': base64Data,
      'createdAt': createdAt,
      'width': width,
      'height': height,
    };
  }

  /// Buat instance dari JSON Map
  factory FileUploadData.fromJson(Map<String, dynamic> json) {
    return FileUploadData(
      id: json['id'] ?? '',
      fileName: json['fileName'] ?? 'Unknown',
      fileExtension: json['fileExtension'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      source: json['source'] ?? 'file',
      base64Data: json['base64Data'] ?? '',
      createdAt: json['createdAt'] ?? '',
      width: json['width'],
      height: json['height'],
    );
  }
}
