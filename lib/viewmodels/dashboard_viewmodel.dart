import 'package:flutter/material.dart';
import '../models/module_model.dart';

class DashboardViewModel extends ChangeNotifier {
  // === State ===
  String _userName = 'adm';
  String _userRole = 'Data Scientist';
  String _userInitials = 'A';
  final String _activeProject = 'Intelligence Creation';
  List<ModuleModel> _modules = [];

  // === Getters ===
  String get userName => _userName;
  String get userRole => _userRole;
  String get userInitials => _userInitials;
  String get activeProject => _activeProject;
  List<ModuleModel> get modules => _modules;

  // === Constructor: Load initial data ===
  DashboardViewModel() {
    _loadModules();
  }

  /// Memuat data modul development lifecycle
  void _loadModules() {
    _modules = [
      ModuleModel(
        number: '01',
        title: 'Problem Framing',
        description: 'Input, Process, Output mapping.',
        progress: 1.0,
        statusColor: Colors.green,
        routeName: '/problem-framing',
      ),
      ModuleModel(
        number: '02',
        title: 'Dataset Definition',
        description: 'Membangun model dataset.',
        progress: 0.6,
        statusColor: Colors.red,
      ),
      ModuleModel(
        number: '03',
        title: 'Data Processing',
        description: 'Univariate, multivariate, fitur.',
        progress: 0.0,
      ),
      ModuleModel(
        number: '04',
        title: 'Model Planning',
        description: 'Perencanaan cerdas & refining.',
        progress: 0.0,
      ),
      ModuleModel(
        number: '05',
        title: 'Training & Testing',
        description: 'Pelatihan dan evaluasi model.',
        progress: 0.0,
      ),
      ModuleModel(
        number: '06',
        title: 'Model Refining',
        description: 'Optimasi hasil model.',
        progress: 0.0,
      ),
      ModuleModel(
        number: '🗄',
        title: 'Local Storage',
        description: 'CRUD SQLite dengan sqflite. Persistence Storage demo.',
        progress: 1.0,
        statusColor: Colors.green,
        routeName: '/local-storage',
      ),
    ];
    notifyListeners();
  }

  /// Update nama user (bisa dipanggil setelah login)
  void setUserInfo({String? name, String? role, String? initials}) {
    if (name != null) _userName = name;
    if (role != null) _userRole = role;
    if (initials != null) _userInitials = initials;
    notifyListeners();
  }

  /// Update progress modul tertentu
  void updateModuleProgress(String moduleNumber, double progress) {
    final index = _modules.indexWhere((m) => m.number == moduleNumber);
    if (index != -1) {
      final old = _modules[index];
      _modules[index] = ModuleModel(
        number: old.number,
        title: old.title,
        description: old.description,
        progress: progress,
        statusColor: progress == 1.0
            ? Colors.green
            : (progress > 0 ? Colors.red : Colors.grey),
        routeName: old.routeName,
      );
      notifyListeners();
    }
  }
}
