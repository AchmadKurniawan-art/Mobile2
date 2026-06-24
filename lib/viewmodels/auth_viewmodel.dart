import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Hasil dari proses autentikasi
enum AuthResult {
  success,
  invalidCredentials,
  registrationSuccess,
  emailAlreadyExists,
}

class AuthViewModel extends ChangeNotifier {
  // === State ===
  bool _isLogin = true;
  bool _isLoading = false;
  String? _errorMessage;
  String _loggedInName = 'User';

  bool get isLogin => _isLogin;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // === Controllers ===
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  // === Data: Daftar user yang terdaftar (disimpan di SharedPreferences) ===
  static const String _usersKey = 'registered_users';

  // Default credentials bawaan (tetap ada sebagai fallback)
  static const String _defaultEmail = 'adm@gmail.com';
  static const String _defaultPassword = 'admin123';
  static const String _defaultName = 'Admin';

  // === Computed Properties ===
  /// Nama user yang terakhir login (untuk dashboard greeting)
  String get loggedInUserName => _loggedInName;

  // === Actions ===

  /// Constructor dengan opsi initial mode
  AuthViewModel({bool initialIsLogin = true}) {
    _isLogin = initialIsLogin;
  }

  /// Toggle antara mode Login dan Sign Up
  void toggleMode(bool login) {
    _isLogin = login;
    _errorMessage = null;
    notifyListeners();
  }

  /// Ambil semua user yang terdaftar dari SharedPreferences
  Future<List<UserModel>> _getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList(_usersKey) ?? [];
    return usersJson
        .map((json) => UserModel.fromJson(jsonDecode(json)))
        .toList();
  }

  /// Simpan daftar user ke SharedPreferences
  Future<void> _saveRegisteredUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson =
        users.map((user) => jsonEncode(user.toJson())).toList();
    await prefs.setStringList(_usersKey, usersJson);
  }

  /// Proses autentikasi utama (login atau signup)
  Future<AuthResult> handleAuth() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulasi network delay
    await Future.delayed(const Duration(seconds: 1));

    AuthResult result;

    if (_isLogin) {
      result = await _handleLogin();
    } else {
      result = await _handleSignUp();
    }

    _isLoading = false;
    notifyListeners();

    return result;
  }

  /// Validasi login terhadap semua credential yang terdaftar
  Future<AuthResult> _handleLogin() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text.trim();

    debugPrint('=== LOGIN ATTEMPT ===');
    debugPrint('Email: "$email"');
    debugPrint('Password: "$password"');

    // Cek terhadap default credential
    if (email == _defaultEmail && password == _defaultPassword) {
      _loggedInName = _defaultName;
      debugPrint('Login berhasil dengan default credential');
      return AuthResult.success;
    }

    // Cek terhadap semua user yang teregistrasi di SharedPreferences
    final users = await _getRegisteredUsers();
    debugPrint('Jumlah user terdaftar: ${users.length}');
    for (int i = 0; i < users.length; i++) {
      debugPrint('User[$i]: email="${users[i].email}", password="${users[i].password}", name="${users[i].name}"');
    }

    for (final user in users) {
      if (email == user.email.trim().toLowerCase() && password == user.password.trim()) {
        _loggedInName = user.name ?? 'User';
        debugPrint('Login berhasil dengan user terdaftar: ${user.email}');
        return AuthResult.success;
      }
    }

    _errorMessage = 'Email atau password salah!';
    debugPrint('Login gagal — tidak ada user yang cocok');
    notifyListeners();
    return AuthResult.invalidCredentials;
  }

  /// Registrasi — simpan credential ke SharedPreferences (persisten)
  Future<AuthResult> _handleSignUp() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text.trim();
    final name = nameController.text.trim();

    debugPrint('=== SIGN UP ATTEMPT ===');
    debugPrint('Email: "$email"');
    debugPrint('Name: "$name"');

    // Cek apakah email sudah terdaftar (termasuk default)
    if (email == _defaultEmail) {
      _errorMessage = 'Email sudah terdaftar!';
      debugPrint('Sign up gagal — email sama dengan default');
      notifyListeners();
      return AuthResult.emailAlreadyExists;
    }

    final users = await _getRegisteredUsers();
    debugPrint('User terdaftar sebelum sign up: ${users.length}');
    
    final emailExists = users.any((user) => user.email.trim().toLowerCase() == email);
    if (emailExists) {
      _errorMessage = 'Email sudah terdaftar!';
      debugPrint('Sign up gagal — email "$email" sudah ada');
      notifyListeners();
      return AuthResult.emailAlreadyExists;
    }

    // Tambahkan user baru ke daftar
    final newUser = UserModel(
      email: email,
      password: password,
      name: name,
    );
    users.add(newUser);
    await _saveRegisteredUsers(users);

    debugPrint('Sign up berhasil! User baru: email="$email", name="$name"');
    debugPrint('Total user sekarang: ${users.length}');

    // Setelah signup sukses, pindah ke mode login
    _isLogin = true;
    notifyListeners();

    return AuthResult.registrationSuccess;
  }

  // === Validasi form (dipanggil dari View) ===
  String? validateEmail(String? value) {
    if (value == null || !value.contains('@')) {
      return 'Email tidak valid';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.length < 4) {
      return 'Password minimal 4 karakter';
    }
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama tidak boleh kosong';
    }
    return null;
  }

  // === Cleanup ===
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }
}
