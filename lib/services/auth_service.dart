import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class AuthService {
  static final AuthService instance = AuthService._init();
  AuthService._init();

  static const String _userKey = 'current_user';
  static const String _usersKey = 'registered_users';
  static const String _isLoggedInKey = 'is_logged_in';

  UserProfile? _currentUser;
  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // Servis başlat ve mevcut kullanıcıyı yükle
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    
    if (isLoggedIn) {
      final userData = prefs.getString(_userKey);
      if (userData != null) {
        _currentUser = UserProfile.fromMap(jsonDecode(userData));
      }
    }
  }

  // Kayıt ol
  Future<({bool success, String message})> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Email validation
    if (!_isValidEmail(email)) {
      return (success: false, message: 'Geçersiz e-posta adresi');
    }

    // Password validation
    if (password.length < 6) {
      return (success: false, message: 'Şifre en az 6 karakter olmalıdır');
    }

    // Mevcut kullanıcıları al
    final usersJson = prefs.getString(_usersKey);
    Map<String, dynamic> users = {};
    if (usersJson != null) {
      users = jsonDecode(usersJson);
    }

    // Email zaten kayıtlı mı kontrol et
    if (users.containsKey(email)) {
      return (success: false, message: 'Bu e-posta adresi zaten kayıtlı');
    }

    // Yeni kullanıcı oluştur
    final user = UserProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      targetSleepHours: 8,
      targetBedtimeHour: 23,
      targetBedtimeMinute: 0,
      targetWakeHour: 7,
      targetWakeMinute: 0,
    );

    // Kullanıcıyı kaydet
    users[email] = {
      'user': user.toMap(),
      'password': _hashPassword(password),
    };

    await prefs.setString(_usersKey, jsonEncode(users));
    
    // Otomatik giriş yap
    await _setCurrentUser(user, prefs);

    return (success: true, message: 'Kayıt başarılı!');
  }

  // Giriş yap
  Future<({bool success, String message})> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Mevcut kullanıcıları al
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) {
      return (success: false, message: 'Kullanıcı bulunamadı');
    }

    final users = jsonDecode(usersJson) as Map<String, dynamic>;

    // Kullanıcıyı bul
    if (!users.containsKey(email)) {
      return (success: false, message: 'E-posta adresi kayıtlı değil');
    }

    final userData = users[email] as Map<String, dynamic>;
    final storedPassword = userData['password'] as String;

    // Şifreyi kontrol et
    if (storedPassword != _hashPassword(password)) {
      return (success: false, message: 'Hatalı şifre');
    }

    // Kullanıcıyı yükle
    final user = UserProfile.fromMap(userData['user'] as Map<String, dynamic>);
    await _setCurrentUser(user, prefs);

    return (success: true, message: 'Giriş başarılı!');
  }

  // Çıkış yap
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.setBool(_isLoggedInKey, false);
    _currentUser = null;
  }

  // Profil güncelle
  Future<bool> updateProfile(UserProfile updatedUser) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Mevcut kullanıcıları al
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return false;

    final users = jsonDecode(usersJson) as Map<String, dynamic>;

    // Kullanıcıyı güncelle
    if (users.containsKey(updatedUser.email)) {
      final userData = users[updatedUser.email] as Map<String, dynamic>;
      userData['user'] = updatedUser.toMap();
      users[updatedUser.email] = userData;
      
      await prefs.setString(_usersKey, jsonEncode(users));
      await _setCurrentUser(updatedUser, prefs);
      
      return true;
    }

    return false;
  }

  // Şifre değiştir
  Future<({bool success, String message})> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      return (success: false, message: 'Oturum açık değil');
    }

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) {
      return (success: false, message: 'Kullanıcı bulunamadı');
    }

    final users = jsonDecode(usersJson) as Map<String, dynamic>;
    final email = _currentUser!.email;

    if (!users.containsKey(email)) {
      return (success: false, message: 'Kullanıcı bulunamadı');
    }

    final userData = users[email] as Map<String, dynamic>;
    final storedPassword = userData['password'] as String;

    if (storedPassword != _hashPassword(currentPassword)) {
      return (success: false, message: 'Mevcut şifre hatalı');
    }

    if (newPassword.length < 6) {
      return (success: false, message: 'Yeni şifre en az 6 karakter olmalıdır');
    }

    userData['password'] = _hashPassword(newPassword);
    users[email] = userData;
    await prefs.setString(_usersKey, jsonEncode(users));

    return (success: true, message: 'Şifre başarıyla değiştirildi');
  }

  // Hesabı sil
  Future<bool> deleteAccount() async {
    if (_currentUser == null) return false;

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return false;

    final users = jsonDecode(usersJson) as Map<String, dynamic>;
    users.remove(_currentUser!.email);
    
    await prefs.setString(_usersKey, jsonEncode(users));
    await logout();

    return true;
  }

  // Yardımcı metodlar
  Future<void> _setCurrentUser(UserProfile user, SharedPreferences prefs) async {
    _currentUser = user;
    await prefs.setString(_userKey, jsonEncode(user.toMap()));
    await prefs.setBool(_isLoggedInKey, true);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  String _hashPassword(String password) {
    // Basit hash (production'da bcrypt kullanılmalı)
    return base64Encode(utf8.encode(password + 'salt_uyku_app'));
  }
}
