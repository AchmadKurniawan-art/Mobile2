import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../helpers/api_config.dart';
import '../models/problem_framing_model.dart';

class ProblemFramingViewModel extends ChangeNotifier {
  
  int _currentStep = 1;
  int get currentStep => _currentStep;

  
  final List<TextEditingController> _namaSistemControllers = [TextEditingController()];
  List<TextEditingController> get namaSistemControllers => _namaSistemControllers;
  
  final TextEditingController deskripsiMasalahController = TextEditingController();
  final TextEditingController siapaTerdampakController = TextEditingController();
  final TextEditingController alasanCerdasController = TextEditingController();

 
  final TextEditingController tujuanUtamaController = TextEditingController();
  final TextEditingController indikatorSuksesController = TextEditingController();

 
  final List<TextEditingController> _dataMasukControllers = [TextEditingController()];
  List<TextEditingController> get dataMasukControllers => _dataMasukControllers;
  
  final TextEditingController sumberDataController = TextEditingController();

  final List<String> _formatDataOptions = [
    'Teks Terstruktur', 'Teks Tidak Terstruktur', 'Gambar', 'Video', 'Audio', 'Data Sensor'
  ];
  List<String> get formatDataOptions => _formatDataOptions;

  final List<String> _selectedFormatData = [];
  List<String> get selectedFormatData => _selectedFormatData;

  
  final List<String> _jenisSistemOptions = [
    'Machine Learning', 'NLP', 'Rule-Based', 'Fuzzy Logic'
  ];
  List<String> get jenisSistemOptions => _jenisSistemOptions;

  final List<String> _selectedJenisSistem = [];
  List<String> get selectedJenisSistem => _selectedJenisSistem;
  
  final TextEditingController algoritmaController = TextEditingController();
  final TextEditingController trainingDataController = TextEditingController();

  
  final TextEditingController sistemMenghasilkanController = TextEditingController();
  final TextEditingController tampilanOutputController = TextEditingController();
  final TextEditingController penggunaOutputController = TextEditingController();

  
  final TextEditingController batasanSistemController = TextEditingController();
  final TextEditingController keterbatasanTeknisController = TextEditingController();

  
  bool validateCurrentStep() {
    switch (_currentStep) {
      case 1:
        return _namaSistemControllers.every((c) => c.text.trim().isNotEmpty) &&
               deskripsiMasalahController.text.trim().isNotEmpty &&
               siapaTerdampakController.text.trim().isNotEmpty &&
               alasanCerdasController.text.trim().isNotEmpty;
      case 2:
        return tujuanUtamaController.text.trim().isNotEmpty &&
               indikatorSuksesController.text.trim().isNotEmpty;
      case 3:
        return _dataMasukControllers.every((c) => c.text.trim().isNotEmpty) &&
               sumberDataController.text.trim().isNotEmpty &&
               _selectedFormatData.isNotEmpty;
      case 4:
        return _selectedJenisSistem.isNotEmpty &&
               algoritmaController.text.trim().isNotEmpty &&
               trainingDataController.text.trim().isNotEmpty;
      case 5:
        return sistemMenghasilkanController.text.trim().isNotEmpty &&
               tampilanOutputController.text.trim().isNotEmpty &&
               penggunaOutputController.text.trim().isNotEmpty;
      case 6:
        return batasanSistemController.text.trim().isNotEmpty &&
               keterbatasanTeknisController.text.trim().isNotEmpty;
      default:
        return false;
    }
  }

  void nextStep() {
    if (_currentStep < 6) {
      _currentStep++;
      notifyListeners();
    }
  }

  void prevStep() {
    if (_currentStep > 1) {
      _currentStep--;
      notifyListeners();
    }
  }

  
  void addNamaSistem() {
    _namaSistemControllers.add(TextEditingController());
    notifyListeners();
  }

  void removeNamaSistem(int index) {
    if (_namaSistemControllers.length > 1) {
      _namaSistemControllers[index].dispose();
      _namaSistemControllers.removeAt(index);
      notifyListeners();
    }
  }

  void addDataMasuk() {
    _dataMasukControllers.add(TextEditingController());
    notifyListeners();
  }

  void removeDataMasuk(int index) {
    if (_dataMasukControllers.length > 1) {
      _dataMasukControllers[index].dispose();
      _dataMasukControllers.removeAt(index);
      notifyListeners();
    }
  }

  
  void toggleFormatData(String option, bool isSelected) {
    if (isSelected) {
      _selectedFormatData.add(option);
    } else {
      _selectedFormatData.remove(option);
    }
    notifyListeners();
  }

  void toggleJenisSistem(String option, bool isSelected) {
    if (isSelected) {
      _selectedJenisSistem.add(option);
    } else {
      _selectedJenisSistem.remove(option);
    }
    notifyListeners();
  }

  
  // State untuk API Loading
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Base URL untuk API (Gunakan postman-echo untuk uji coba simulasi sukses POST sementara)
  // Base URL untuk API
  final String baseUrl = ApiConfig.projectsEndpoint;


  // 1. POST -> Mengirim data baru ke server (dengan fallback ke lokal)
  Future<bool> saveToServer() async {
    _isLoading = true;
    notifyListeners();

    try {
      DateTime now = DateTime.now();
      String formattedDate = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";

      ProblemFramingData newData = ProblemFramingData(
        id: 0, // ID di-generate oleh server
        namaSistem: _namaSistemControllers.map((c) => c.text).join(", "),
        deskripsi: deskripsiMasalahController.text,
        tanggal: formattedDate,
        detail: {
          'Target Terdampak': siapaTerdampakController.text,
          'Alasan Cerdas': alasanCerdasController.text,
          'Tujuan Utama': tujuanUtamaController.text,
          'Indikator Sukses': indikatorSuksesController.text,
          'Data Masuk': _dataMasukControllers.map((c) => c.text).join(", "),
          'Sumber Data': sumberDataController.text,
          'Format Data': _selectedFormatData.join(", "),
          'Jenis Sistem': _selectedJenisSistem.join(", "),
          'Algoritma': algoritmaController.text,
          'Training Data': trainingDataController.text,
          'Output Menghasilkan': sistemMenghasilkanController.text,
          'Tampilan Output': tampilanOutputController.text,
          'Pengguna Output': penggunaOutputController.text,
          'Apa yang tidak bisa dilakukan': batasanSistemController.text,
          'Keterbatasan Teknis': keterbatasanTeknisController.text,
        }
      );

      // Coba kirim ke server terlebih dahulu
      try {
        final response = await http.post(
          Uri.parse(baseUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(newData.toJson()),
        ).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200 || response.statusCode == 201) {
          debugPrint('Data berhasil dikirim ke server');
        } else {
          debugPrint('Server response: ${response.statusCode}, simpan lokal saja');
        }
      } catch (e) {
        debugPrint('API tidak tersedia, simpan lokal saja: $e');
      }

      // Selalu simpan ke lokal sebagai backup/penyimpanan utama
      await _saveBackupLocal(newData);
      return true;
    } catch (e) {
      debugPrint('Error saat menyimpan: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. GET -> Mengambil data dari server
  Future<List<ProblemFramingData>> fetchFromServer() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        List<dynamic> parsed = jsonDecode(response.body);
        return parsed.map((json) => ProblemFramingData.fromJson(json)).toList();
      } else {
        debugPrint('Gagal mengambil data: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error GET API: $e');
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 3. PUT -> Memperbarui data yang ada di server berdasarkan ID
  Future<bool> updateToServer(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      // (Isi sama dengan pembuatan object ProblemFramingData saat POST, sesuaikan datanya)
      DateTime now = DateTime.now();
      String formattedDate = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";

      ProblemFramingData updatedData = ProblemFramingData(
        id: id,
        namaSistem: _namaSistemControllers.map((c) => c.text).join(", "),
        deskripsi: deskripsiMasalahController.text,
        tanggal: formattedDate,
        detail: { /* Sama seperti detail di atas */ }
      );

      final response = await http.put(
        Uri.parse('$baseUrl/$id/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updatedData.toJson()),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error PUT API: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 4. DELETE -> Menghapus data dari server berdasarkan ID
  Future<bool> deleteFromServer(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id/'));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      debugPrint('Error DELETE API: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Backup fungsi lokal seperti yang sebelumnya ada
  Future<void> _saveBackupLocal(ProblemFramingData newData) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedItems = prefs.getStringList('problem_framing_data') ?? [];
    int newId = savedItems.length + 1;
    
    // Ganti id lokal
    ProblemFramingData localData = ProblemFramingData(
        id: newId, 
        namaSistem: newData.namaSistem, 
        deskripsi: newData.deskripsi, 
        tanggal: newData.tanggal, 
        detail: newData.detail
    );
    
    savedItems.add(jsonEncode(localData.toJson()));
    await prefs.setStringList('problem_framing_data', savedItems);
  }

  
  @override
  void dispose() {
    for (var controller in _namaSistemControllers) {
      controller.dispose();
    }
    for (var controller in _dataMasukControllers) {
      controller.dispose();
    }
    deskripsiMasalahController.dispose();
    siapaTerdampakController.dispose();
    alasanCerdasController.dispose();
    tujuanUtamaController.dispose();
    indikatorSuksesController.dispose();
    sumberDataController.dispose();
    algoritmaController.dispose();
    trainingDataController.dispose();
    sistemMenghasilkanController.dispose();
    tampilanOutputController.dispose();
    penggunaOutputController.dispose();
    batasanSistemController.dispose();
    keterbatasanTeknisController.dispose();

    super.dispose();
  }
}
