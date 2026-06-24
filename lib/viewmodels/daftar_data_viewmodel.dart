import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../helpers/api_config.dart';
import '../models/problem_framing_model.dart';

class DaftarDataViewModel extends ChangeNotifier {
  List<ProblemFramingData> dataList = [];
  bool isLoading = false;
  String errorMessage = '';

  final String _apiUrl = ApiConfig.projectsEndpoint;

  // Mengambil data dari API Django dengan fallback ke SharedPreferences.
  Future<void> fetchData() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      // 1. Coba ambil dari API Django
      final response = await http.get(Uri.parse(_apiUrl)).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          List<dynamic> projects = responseData['projects'];
          dataList = projects.map((json) => ProblemFramingData.fromJson(json)).toList();
          isLoading = false;
          notifyListeners();
          return;
        }
      }
    } catch (e) {
      debugPrint("API Error: $e. Mencoba memuat data lokal...");
    }

    // 2. Jika API gagal, gunakan SharedPreferences (Lokal)
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> savedItems = prefs.getStringList('problem_framing_data') ?? [];
      
      if (savedItems.isNotEmpty) {
        dataList = savedItems.map((item) {
          final decoded = jsonDecode(item);
          return ProblemFramingData.fromJson(decoded);
        }).toList().reversed.toList();
      } else {
        _loadMockData();
      }
    } catch (e) {
      errorMessage = "Gagal memuat data lokal.";
      _loadMockData();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _loadMockData() {
    dataList = [
      ProblemFramingData(
        id: 1,
        namaSistem: 'Sistem Cerdas Deteksi Spam Email',
        deskripsi: 'Email spam memenuhi inbox dan mengganggu produktivitas karyawan secara masif setiap hari.',
        tanggal: '09 April 2026',
        detail: {
          'Target Terdampak': 'Karyawan / User Email',
          'Alasan Cerdas': 'Terlalu banyak varian teks acak untuk dikonfigurasi secara manual/hardcode',
          'Tujuan Utama': 'Mengurangi minimal 95% email spam',
          'Jenis Sistem': 'Machine Learning, NLP'
        }
      ),
      ProblemFramingData(
        id: 2,
        namaSistem: 'Analisis Sentimen Otomatis Twitter',
        deskripsi: 'Sulitnya mengetahui opini pelanggan dari berbagai post social media secara real-time pada saat viral.',
        tanggal: '08 April 2026',
        detail: {
          'Target Terdampak': 'Tim Marketing & Operasional',
          'Alasan Cerdas': 'Membaca jutaan cuitan teks untuk digolongkan emosinya',
          'Tujuan Utama': 'Pemetaan sentimen brand di social media real-time',
          'Jenis Sistem': 'Deep Learning, NLP'
        }
      ),
      ProblemFramingData(
        id: 3,
        namaSistem: 'Prediksi Kerusakan Mesin Pabrik',
        deskripsi: 'Mesin tiba-tiba mati mendadak menghentikan alur produksi. Sensor IoT telah tersambung tapi belum diolah.',
        tanggal: '05 April 2026',
        detail: {
          'Target Terdampak': 'Manajer Pabrik / Mesin',
          'Alasan Cerdas': 'Mencari anomali pola waktu dari milyaran baris data sensor yang tidak terlihat mata manusia',
          'Tujuan Utama': 'Memprediksi H-7 kerusakan',
          'Jenis Sistem': 'Machine Learning'
        }
      ),
    ];
  }

  // Fungsi Logika DELETE secara Lokal agar Uji Coba Berfungsi
  Future<void> deleteData(int id) async {
    // Simulasi Menghapus data API/Lokal
    dataList.removeWhere((element) => element.id == id);
    
    // Perbarui SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    List<String> updatedItems = dataList.map((item) => jsonEncode(item.toJson())).toList();
    // Membalikkan kembalian list jika diperlukan
    await prefs.setStringList('problem_framing_data', updatedItems.reversed.toList());
    
    // Ini adalah kunci agar layarnya ikut dihapus (update layarnya)
    notifyListeners(); 
  }

  // Fungsi Logika UPDATE (PUT) secara Lokal untuk Uji Coba
  Future<void> simulateUpdateData(int id) async {
    // Cari index elemen yang dituju
    int index = dataList.indexWhere((element) => element.id == id);
    if (index != -1) {
      // Bikin objek tiruan yang field namanya dirubah (Simulasi data datang diedit dari Form)
      ProblemFramingData oldData = dataList[index];
      ProblemFramingData updatedData = ProblemFramingData(
        id: oldData.id,
        namaSistem: oldData.namaSistem + " [Telah Diperbarui ✏️]", // Edit Simpel
        deskripsi: oldData.deskripsi,
        tanggal: oldData.tanggal,
        detail: oldData.detail,
      );

      // Timpa datanya
      dataList[index] = updatedData;

      // Simpan perubahan ke local storage
      final prefs = await SharedPreferences.getInstance();
      List<String> updatedItems = dataList.map((item) => jsonEncode(item.toJson())).toList();
      await prefs.setStringList('problem_framing_data', updatedItems.reversed.toList());

      // Refresh layaar
      notifyListeners();
    }
  }
}
