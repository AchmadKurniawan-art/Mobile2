import 'package:flutter/material.dart';
import '../models/founder_model.dart';

class TentangKamiViewModel extends ChangeNotifier {
  // === State ===
  List<FounderModel> _founders = [];

  // === Getters ===
  List<FounderModel> get founders => _founders;

  // Page content
  String get pageTitle => 'The Founders';
  String get pageSubtitle => 'Mengenal tim di balik Intelligence Creation.';
  String get copyright =>
      '\u00a9 2026 Intelligence Creation. All rights reserved.';

  // === Constructor ===
  TentangKamiViewModel() {
    _loadFounders();
  }

  /// Memuat data founder tim
  void _loadFounders() {
    _founders = [
      FounderModel(name: 'Daniel Jefferson'),
      FounderModel(name: 'Achmad Kurniawan'),
      FounderModel(name: 'Muhammad Daffa'),
      FounderModel(name: 'Nino Sebastiano'),
    ];
    notifyListeners();
  }
}
