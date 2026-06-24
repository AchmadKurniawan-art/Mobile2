import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/api_user_model.dart';

class ApiUserViewModel extends ChangeNotifier {
  List<ApiUserModel> _users = [];
  List<ApiUserModel> get users => _users;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String errorMessage = '';

  Future<void> fetchUsers() async {
    _isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/users'),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        _users = data.map((json) => ApiUserModel.fromJson(json)).toList();
      } else {
        errorMessage = 'Server merespon dengan status: ${response.statusCode}';
      }
    } catch (e) {
      errorMessage = "Error tidak terduga: $e";
      debugPrint(errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
