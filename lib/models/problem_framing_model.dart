import 'dart:convert';

class ProblemFramingData {
  final int id;
  final String namaSistem;
  final String deskripsi;
  final String tanggal;
  final Map<String, dynamic> detail;

  ProblemFramingData({
    required this.id,
    required this.namaSistem,
    required this.deskripsi,
    required this.tanggal,
    required this.detail,
  });

  // ─── API / SharedPreferences (JSON) ───────────────────────────────────────

  /// Membuat model dari response JSON API Django.
  /// Django mengembalikan field: project_id, name, description, created_at, systems_count, distribution
  factory ProblemFramingData.fromJson(Map<String, dynamic> json) {
    // Ambil distribusi sistem jika ada (dari Django)
    final Map<String, dynamic> distribution = json['distribution'] ?? {};
    final Map<String, dynamic> detail = {
      if (json['description'] != null && json['description'].toString().isNotEmpty)
        'Deskripsi': json['description'].toString(),
      if (distribution.isNotEmpty) ...{
        'Structured': distribution['structured']?.toString() ?? '0',
        'NLP': distribution['nlp']?.toString() ?? '0',
        'Vision': distribution['vision']?.toString() ?? '0',
      },
      if (json['systems_count'] != null)
        'Jumlah Sistem': json['systems_count'].toString(),
      // Fallback: jika data dari lokal (format lama)
      ...?json['detail'] as Map<String, dynamic>?,
    };

    return ProblemFramingData(
      // Prioritaskan 'id' integer, fallback ke 0. project_id disimpan di detail.
      id: json['id'] is int
          ? json['id'] as int
          : (json['id'] != null ? int.tryParse(json['id'].toString()) ?? 0 : 0),
      namaSistem: json['name'] ?? json['nama_sistem'] ?? 'Unnamed Project',
      deskripsi: json['description'] ?? json['deskripsi_masalah'] ?? 'Tidak ada deskripsi',
      tanggal: json['created_at'] ?? 'Baru saja',
      detail: detail,
    );
  }

  /// Mengubah model ke JSON untuk dikirim ke API Django (POST).
  /// Django endpoint /api/projects/ mengharapkan field: name, description
  Map<String, dynamic> toJson() {
    return {
      'name': namaSistem,
      'description': deskripsi,
      // Field lokal untuk SharedPreferences backup
      'id': id,
      'nama_sistem': namaSistem,
      'deskripsi_masalah': deskripsi,
      'created_at': tanggal,
      'detail': detail,
    };
  }

  // ─── SQLite (Map) ─────────────────────────────────────────────────────────
  // 'detail' disimpan sebagai JSON string karena SQLite tidak mendukung tipe Map.

  factory ProblemFramingData.fromMap(Map<String, dynamic> map) {
    return ProblemFramingData(
      id: map['id'] ?? 0,
      namaSistem: map['nama_sistem'] ?? 'Unnamed Project',
      deskripsi: map['deskripsi_masalah'] ?? 'Tidak ada deskripsi',
      tanggal: map['created_at'] ?? 'Baru saja',
      detail: map['detail_json'] != null
          ? Map<String, dynamic>.from(jsonDecode(map['detail_json']))
          : {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      // 'id' dikosongkan saat INSERT agar AUTOINCREMENT bekerja (id = 0 atau negatif berarti baru)
      if (id > 0) 'id': id,
      'nama_sistem': namaSistem,
      'deskripsi_masalah': deskripsi,
      'created_at': tanggal,
      'detail_json': jsonEncode(detail), // encode Map ke JSON string
    };
  }
}
