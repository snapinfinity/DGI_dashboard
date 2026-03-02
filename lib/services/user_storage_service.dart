import 'package:hive_flutter/hive_flutter.dart';

class UserStorageService {
  static const String _boxName = 'userBox';
  static const String _userKey = 'currentUser';

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  // Save user data
  static Future<void> saveUser({
    required String uid,
    required String email,
    String? displayName,
  }) async {
    final box = Hive.box(_boxName);
    await box.put(_userKey, {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'loginTime': DateTime.now().toIso8601String(),
    });
  }

  // Get user data
  static Map<String, dynamic>? getUser() {
    try {
      if (!Hive.isBoxOpen(_boxName)) {
        return null;
      }
      final box = Hive.box(_boxName);
      final userData = box.get(_userKey);
      if (userData != null) {
        return Map<String, dynamic>.from(userData as Map);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    return getUser() != null;
  }

  // Clear user data (logout)
  static Future<void> clearUser() async {
    final box = Hive.box(_boxName);
    await box.delete(_userKey);
  }

  // Get user email
  static String? getUserEmail() {
    final userData = getUser();
    return userData?['email'] as String?;
  }

  // Get user ID
  static String? getUserId() {
    final userData = getUser();
    return userData?['uid'] as String?;
  }
}
