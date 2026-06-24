import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project_model.dart';
import '../models/project_detail_model.dart';
import '../helpers/api_service.dart';

class ProjectViewModel extends ChangeNotifier {
  List<ProjectModel> _projects = [];
  Map<String, List<SystemModel>> _projectSystems = {};

  ProjectViewModel() {
    _loadFromLocal();
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final projectsStr = prefs.getString('local_projects');
      if (projectsStr != null) {
        final List decoded = jsonDecode(projectsStr);
        _projects = decoded.map((e) => ProjectModel.fromJson(e)).toList();
      }

      final systemsStr = prefs.getString('local_systems');
      if (systemsStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(systemsStr);
        _projectSystems = decoded.map((key, value) {
          final list = value as List;
          return MapEntry(key, list.map((e) => SystemModel.fromJson(e)).toList());
        });
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Load local data error: $e');
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final projectsJson = _projects.map((p) => p.toJson()).toList();
      await prefs.setString('local_projects', jsonEncode(projectsJson));

      final systemsJson = _projectSystems.map((key, value) {
        return MapEntry(key, value.map((e) => e.toJson()).toList());
      });
      await prefs.setString('local_systems', jsonEncode(systemsJson));
    } catch (e) {
      debugPrint('Save local data error: $e');
    }
  }
  List<ProjectModel> get projects => _projects;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  ProjectDetailModel? _currentProjectDetail;
  ProjectDetailModel? get currentProjectDetail => _currentProjectDetail;

  bool _isDetailLoading = false;
  bool get isDetailLoading => _isDetailLoading;

  Timer? _pollingTimer;

  // Start polling every 5 seconds (was 500ms, too aggressive)
  void startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      silentFetchProjects();
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }

  // ─── FETCH PROJECTS (API-first, local fallback) ────────────────
  Future<void> fetchProjects() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final apiProjects = await ApiService.fetchProjects();
      if (apiProjects != null) {
        _projects = apiProjects.map((e) => ProjectModel.fromApiJson(e)).toList();
        await _saveToLocal();
      }
      // If API fails, _projects already has cached local data from _loadFromLocal()
    } catch (e) {
      debugPrint('Project fetch error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch projects without showing loading state (for polling)
  Future<void> silentFetchProjects() async {
    try {
      final apiProjects = await ApiService.fetchProjects();
      if (apiProjects != null) {
        _projects = apiProjects.map((e) => ProjectModel.fromApiJson(e)).toList();
        await _saveToLocal();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Silent fetch error: $e');
    }
  }

  // ─── DELETE PROJECT (API-first, sync with server) ──────────────
  Future<bool> deleteProject(String projectId) async {
    try {
      final success = await ApiService.deleteProject(projectId);
      if (success) {
        // API confirmed deletion — now safe to remove locally
        _projects.removeWhere((p) => p.projectId == projectId);
        _projectSystems.remove(projectId);
        await _saveToLocal();
        notifyListeners();
        return true;
      }
      
      // API returned failure — do NOT delete locally to stay in sync
      debugPrint('API deleteProject returned failure, keeping local data');
      return false;
    } catch (e) {
      debugPrint('Delete project error: $e');
      // Network error / timeout — do NOT delete locally
      return false;
    }
  }

  // ─── DELETE SYSTEM (API-first, sync with server) ───────────────
  Future<bool> deleteSystem(int id) async {
    try {
      // Find projectId for this system
      String? targetProjectId;
      if (_currentProjectDetail != null) {
        targetProjectId = _currentProjectDetail!.projectId;
      }

      if (targetProjectId == null) {
        debugPrint('Delete system error: no projectId found');
        return false;
      }

      // Try API delete and CHECK the result
      final success = await ApiService.deleteSystem(targetProjectId, id);
      if (success) {
        // API confirmed deletion — now safe to remove locally
        if (_currentProjectDetail != null) {
          _currentProjectDetail!.systems.removeWhere((s) => s.id == id);
          _projectSystems[_currentProjectDetail!.projectId] = _currentProjectDetail!.systems;
          await _saveToLocal();
          notifyListeners();
        }
        return true;
      }

      // API returned failure — do NOT delete locally to stay in sync
      debugPrint('API deleteSystem returned failure, keeping local data');
      return false;
    } catch (e) {
      debugPrint('Delete system error: $e');
      // Network error / timeout — do NOT delete locally
      return false;
    }
  }

  // ─── FETCH PROJECT DETAIL (API-first, local fallback) ──────────
  Future<void> fetchProjectDetail(String projectId) async {
    _isDetailLoading = true;
    _errorMessage = '';
    _currentProjectDetail = null;
    notifyListeners();

    try {
      // Try API first
      final apiData = await ApiService.fetchProjectDetail(projectId);
      if (apiData != null) {
        final projectJson = apiData['project'] as Map<String, dynamic>;
        final systemsList = apiData['systems'] as List;

        final systems = systemsList
            .map((e) => SystemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        _currentProjectDetail = ProjectDetailModel(
          id: projectJson['id'] ?? 0,
          projectId: projectJson['project_id'] ?? projectId,
          name: projectJson['name'] ?? 'Unknown',
          createdAt: projectJson['created_at'] ?? '',
          systems: systems,
        );

        // Cache systems locally
        _projectSystems[projectId] = systems;
        await _saveToLocal();
      } else {
        // Fallback to local data
        final project = _projects.firstWhere(
          (p) => p.projectId == projectId,
          orElse: () => ProjectModel(id: 0, projectId: projectId, projectName: 'Unknown Project', createdDate: DateTime.now().toIso8601String()),
        );

        _currentProjectDetail = ProjectDetailModel(
          id: project.id,
          projectId: project.projectId,
          name: project.projectName,
          createdAt: project.createdDate,
          systems: _projectSystems[projectId] ?? [], 
        );
      }
    } catch (e) {
      _errorMessage = 'Failed to load project detail';
      debugPrint('Project detail fetch error: $e');
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  // ─── CREATE PROJECT (API-first, local fallback) ────────────────
  Future<bool> createProject(String name) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final apiResult = await ApiService.createProject(name);
      
      if (apiResult != null) {
        // API success — create model from API response
        final newProject = ProjectModel(
          id: apiResult['created_at_timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
          projectId: apiResult['project_id'] ?? '',
          projectName: apiResult['name'] ?? name,
          createdDate: apiResult['created_at_formatted'] ?? DateTime.now().toIso8601String().split('T')[0],
        );

        _projects.insert(0, newProject);
        _projectSystems[newProject.projectId] = [];
        await _saveToLocal();
        return true;
      } else {
        // API failed — create locally as fallback
        final newId = DateTime.now().millisecondsSinceEpoch;
        final newProject = ProjectModel(
          id: newId,
          projectId: 'PROJ-${newId.toString().substring(newId.toString().length - 5)}',
          projectName: name,
          createdDate: DateTime.now().toIso8601String().split('T')[0],
        );

        _projects.insert(0, newProject);
        _projectSystems[newProject.projectId] = [];
        await _saveToLocal();

        _errorMessage = 'Server tidak tersedia. Project disimpan secara lokal.';
        return true;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat membuat project';
      debugPrint('Project creation error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> createSystem(String projectId, SystemModel system) async {
    try {
      // Try API first — so system appears on web
      final apiResult = await ApiService.createSystem(projectId, {
        'name': system.name,
        'modality': system.modality,
        'problem_type': system.problemType,
      });

      SystemModel systemToStore;
      if (apiResult != null) {
        // Use server-generated ID and data
        systemToStore = SystemModel.fromJson(apiResult);
      } else {
        // Fallback: store locally with original data
        debugPrint('API createSystem failed, saving locally only');
        systemToStore = system;
      }

      if (!_projectSystems.containsKey(projectId)) {
        _projectSystems[projectId] = [];
      }
      _projectSystems[projectId]!.add(systemToStore);
      
      // Update current project detail if it's currently open
      if (_currentProjectDetail != null && _currentProjectDetail!.projectId == projectId) {
        _currentProjectDetail!.systems.add(systemToStore);
      }
      
      await _saveToLocal();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Create system error: $e');
      return false;
    }
  }
}
