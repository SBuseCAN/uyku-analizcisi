import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _authService.isLoggedIn;
  UserProfile? get currentUser => _authService.currentUser;

  // Servis başlat
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    await _authService.initialize();
    
    _isLoading = false;
    notifyListeners();
  }

  // Kayıt ol
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.register(
      name: name,
      email: email,
      password: password,
    );

    _isLoading = false;
    if (!result.success) {
      _error = result.message;
    }
    notifyListeners();

    return result.success;
  }

  // Giriş yap
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.login(
      email: email,
      password: password,
    );

    _isLoading = false;
    if (!result.success) {
      _error = result.message;
    }
    notifyListeners();

    return result.success;
  }

  // Çıkış yap
  Future<void> logout() async {
    await _authService.logout();
    notifyListeners();
  }

  // Profil güncelle
  Future<bool> updateProfile(UserProfile updatedUser) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final success = await _authService.updateProfile(updatedUser);

    _isLoading = false;
    if (!success) {
      _error = 'Profil güncellenemedi';
    }
    notifyListeners();

    return success;
  }

  // Şifre değiştir
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    _isLoading = false;
    if (!result.success) {
      _error = result.message;
    }
    notifyListeners();

    return result.success;
  }

  // Hesabı sil
  Future<bool> deleteAccount() async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.deleteAccount();

    _isLoading = false;
    notifyListeners();

    return success;
  }

  // Hata temizle
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
