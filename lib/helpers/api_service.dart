import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';

/// Centralized API service layer for communicating with the Django backend.
/// Provides methods for project CRUD operations and system management.
class ApiService {
  static const Duration _timeout = Duration(seconds: 10);

  // ─── PROJECT LIST ──────────────────────────────────────────────
  /// Fetches all projects from the Django backend.
  /// Returns a list of project JSON maps, or null on failure.
  static Future<List<Map<String, dynamic>>?> fetchProjects() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/project/list/'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return List<Map<String, dynamic>>.from(data['projects']);
        }
      }
      debugPrint('API fetchProjects failed: ${response.statusCode}');
      return null;
    } catch (e) {
      debugPrint('API fetchProjects error: $e');
      return null;
    }
  }

  // ─── CREATE PROJECT ────────────────────────────────────────────
  /// Creates a new project on the Django backend.
  /// [name] is the project name.
  /// Returns the created project JSON map on success, or null on failure.
  /// Uses the JSON API endpoint which auto-generates project_id.
  static Future<Map<String, dynamic>?> createProject(String name) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/project/create/'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: json.encode({'name': name}),
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return Map<String, dynamic>.from(data['project']);
        }
        debugPrint('API createProject failed: ${data['message']}');
      } else {
        debugPrint('API createProject HTTP ${response.statusCode}');
      }
      return null;
    } catch (e) {
      debugPrint('API createProject error: $e');
      return null;
    }
  }

  // ─── DELETE PROJECT ────────────────────────────────────────────
  /// Deletes a project on the Django backend.
  /// [projectId] is the 5-char project ID string (e.g. "XDORP").
  static Future<bool> deleteProject(String projectId) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/project/$projectId/delete/'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      }
      debugPrint('API deleteProject HTTP ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('API deleteProject error: $e');
      return false;
    }
  }

  // ─── PROJECT DETAIL ────────────────────────────────────────────
  /// Fetches project detail including all systems from the Django backend.
  /// [projectId] is the 5-char project ID string.
  static Future<Map<String, dynamic>?> fetchProjectDetail(
      String projectId) async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/project/$projectId/detail/'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return data;
        }
      }
      debugPrint('API fetchProjectDetail HTTP ${response.statusCode}');
      return null;
    } catch (e) {
      debugPrint('API fetchProjectDetail error: $e');
      return null;
    }
  }

  // ─── DELETE SYSTEM ─────────────────────────────────────────────
  /// Deletes a system within a project on the Django backend.
  static Future<bool> deleteSystem(String projectId, int systemId) async {
    try {
      final response = await http
          .post(
            Uri.parse(
                '${ApiConfig.baseUrl}/project/$projectId/systems/$systemId/delete/'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      }
      debugPrint('API deleteSystem HTTP ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('API deleteSystem error: $e');
      return false;
    }
  }

  // ─── CREATE SYSTEM ─────────────────────────────────────────────
  /// Creates a new system within a project on the Django backend.
  /// Returns the created system JSON map on success, or null on failure.
  static Future<Map<String, dynamic>?> createSystem(
      String projectId, Map<String, dynamic> systemData) async {
    try {
      final response = await http
          .post(
            Uri.parse(
                '${ApiConfig.baseUrl}/project/$projectId/systems/create/'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(systemData),
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return Map<String, dynamic>.from(data['system']);
        }
        debugPrint('API createSystem failed: ${data['message']}');
      } else {
        debugPrint('API createSystem HTTP ${response.statusCode}');
      }
      return null;
    } catch (e) {
      debugPrint('API createSystem error: $e');
      return null;
    }
  }
}
