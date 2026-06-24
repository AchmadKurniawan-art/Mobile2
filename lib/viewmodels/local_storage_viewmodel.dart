import 'dart:math';
import 'package:flutter/material.dart';
import '../helpers/db_helper.dart';
import '../models/problem_framing_model.dart';

/// ViewModel untuk halaman Local Storage (SQLite).
/// Mengelola operasi CRUD menggunakan DBHelper.
class LocalStorageViewModel extends ChangeNotifier {
  final DBHelper _db = DBHelper();

  List<ProblemFramingData> dataList = [];
  bool isLoading = false;
  String errorMessage = '';
  String successMessage = '';

  // ─────────────────────────────────────────────────────────────────────────
  //  READ — Ambil semua data dari SQLite
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> fetchData() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      dataList = await _db.getAllProblems();
    } catch (e) {
      errorMessage = 'Gagal memuat data dari SQLite: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  CREATE — Tambah data baru ke SQLite
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> insertData({
    required String namaSistem,
    required String deskripsi,
    String? tanggal,
  }) async {
    isLoading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final now = tanggal ?? _formatDate(DateTime.now());
      final newData = ProblemFramingData(
        id: 0, // akan di-auto-increment oleh SQLite
        namaSistem: namaSistem.trim(),
        deskripsi: deskripsi.trim(),
        tanggal: now,
        detail: {
          'Target Terdampak': 'Belum diisi',
          'Alasan Cerdas': 'Belum diisi',
          'Tujuan Utama': 'Belum diisi',
          'Jenis Sistem': 'Belum diisi',
        },
      );

      await _db.insertProblem(newData);
      successMessage = 'Data berhasil ditambahkan ke SQLite! ✅';
      await fetchData(); // refresh list
    } catch (e) {
      errorMessage = 'Gagal menambah data: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  UPDATE — Perbarui data di SQLite berdasarkan ID
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> updateData(int id, String namaBaru, String deskripsiBaru) async {
    isLoading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final existing = await _db.getProblemById(id);
      if (existing == null) {
        errorMessage = 'Data dengan ID $id tidak ditemukan.';
        return;
      }

      final updated = ProblemFramingData(
        id: id,
        namaSistem: namaBaru.trim(),
        deskripsi: deskripsiBaru.trim(),
        tanggal: existing.tanggal,
        detail: existing.detail,
      );

      await _db.updateProblem(updated);
      successMessage = 'Data ID $id berhasil diperbarui! ✏️';
      await fetchData(); // refresh list
    } catch (e) {
      errorMessage = 'Gagal memperbarui data: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  DELETE — Hapus data dari SQLite berdasarkan ID
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> deleteData(int id) async {
    isLoading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      await _db.deleteProblem(id);
      successMessage = 'Data ID $id berhasil dihapus! 🗑️';
      await fetchData(); // refresh list
    } catch (e) {
      errorMessage = 'Gagal menghapus data: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  HELPER — Seed data contoh untuk demo
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> seedSampleData() async {
    isLoading = true;
    notifyListeners();

    final sampleData = [
      ProblemFramingData(
        id: 0,
        namaSistem: 'Sistem Deteksi Spam Email',
        deskripsi: 'Email spam memenuhi inbox dan mengganggu produktivitas karyawan setiap hari.',
        tanggal: '09 April 2026',
        detail: {
          'Target Terdampak': 'Karyawan / User Email',
          'Alasan Cerdas': 'Terlalu banyak varian teks acak untuk dikonfigurasi manual',
          'Tujuan Utama': 'Mengurangi 95% email spam',
          'Jenis Sistem': 'Machine Learning, NLP',
        },
      ),
      ProblemFramingData(
        id: 0,
        namaSistem: 'Analisis Sentimen Twitter',
        deskripsi: 'Sulitnya mengetahui opini pelanggan dari berbagai post social media secara real-time.',
        tanggal: '08 April 2026',
        detail: {
          'Target Terdampak': 'Tim Marketing & Operasional',
          'Alasan Cerdas': 'Membaca jutaan cuitan untuk digolongkan emosinya',
          'Tujuan Utama': 'Pemetaan sentimen brand di social media',
          'Jenis Sistem': 'Deep Learning, NLP',
        },
      ),
      ProblemFramingData(
        id: 0,
        namaSistem: 'Prediksi Kerusakan Mesin Pabrik',
        deskripsi: 'Mesin tiba-tiba mati mendadak menghentikan alur produksi. Sensor IoT terpasang tapi belum diolah.',
        tanggal: '05 April 2026',
        detail: {
          'Target Terdampak': 'Manajer Pabrik / Mesin',
          'Alasan Cerdas': 'Mencari anomali pola waktu dari miliaran data sensor',
          'Tujuan Utama': 'Memprediksi kerusakan H-7 sebelum terjadi',
          'Jenis Sistem': 'Machine Learning',
        },
      ),
    ];

    try {
      for (final data in sampleData) {
        await _db.insertProblem(data);
      }
      successMessage = '${sampleData.length} data contoh berhasil ditambahkan! 🌱';
      await fetchData();
    } catch (e) {
      errorMessage = 'Gagal seed data: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  Utilitas format tanggal
  // ─────────────────────────────────────────────────────────────────────────
  String _formatDate(DateTime dt) {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${dt.day} ${months[dt.month]} ${dt.year}';
  }

  void clearMessages() {
    errorMessage = '';
    successMessage = '';
    notifyListeners();
  }
}
