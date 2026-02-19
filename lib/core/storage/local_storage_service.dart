import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart';

class LocalStorageService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _bookmarksKey = 'bookmarks';

  final SharedPreferences _prefs;

  LocalStorageService({required SharedPreferences prefs}) : _prefs = prefs;

  Future<bool> saveToken(String token) async {
    return await _prefs.setString(_tokenKey, token);
  }

  String? getToken() {
    return _prefs.getString(_tokenKey);
  }

  Future<bool> saveUser(User user) async {
    final userJson = jsonEncode(user.toJson());
    return await _prefs.setString(_userKey, userJson);
  }

  User? getUser() {
    final userJson = _prefs.getString(_userKey);
    if (userJson == null) return null;

    try {
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      return User.fromJson(userMap);
    } catch (e) {
      return null;
    }
  }

  Future<bool> setIsLoggedIn(bool isLoggedIn) async {
    return await _prefs.setBool(_isLoggedInKey, isLoggedIn);
  }

  bool isLoggedIn() {
    return _prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<bool> clearAuth() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    await _prefs.remove(_isLoggedInKey);
    return true;
  }

  Map<String, dynamic>? getSavedAuthData() {
    final token = getToken();
    final user = getUser();

    if (token != null && user != null) {
      return {'token': token, 'user': user};
    }
    return null;
  }

  // Bookmark methods
  Future<bool> saveBookmarks(List<Map<String, dynamic>> bookmarks) async {
    final bookmarksJson = jsonEncode(bookmarks);
    return await _prefs.setString(_bookmarksKey, bookmarksJson);
  }

  List<Map<String, dynamic>> getBookmarks() {
    final bookmarksJson = _prefs.getString(_bookmarksKey);
    if (bookmarksJson == null) return [];

    try {
      final decoded = jsonDecode(bookmarksJson) as List<dynamic>;
      return decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> clearBookmarks() async {
    return await _prefs.remove(_bookmarksKey);
  }
}
