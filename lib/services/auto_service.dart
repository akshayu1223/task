
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const _loginKey = 'isLoggedIn';
  static const _currentUserEmailKey = 'currentUserEmail';


  Future<bool> signup(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('${user.email}-pass')) return false; // already exists

    await prefs.setString('${user.email}-pass', user.password);
    await prefs.setString('${user.email}-name', user.name);
    return true;
  }

  Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedPass = prefs.getString('$email-pass');
    if (storedPass == null || storedPass != password) return false;

    await prefs.setBool(_loginKey, true);
    await prefs.setString(_currentUserEmailKey, email);
    return true;
  }


  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loginKey, false);
    await prefs.remove(_currentUserEmailKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loginKey) ?? false;
  }

  Future<String?> getCurrentUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_currentUserEmailKey);
    if (email == null) return null;
    return prefs.getString('$email-name');
  }


  Future<Map<String, String>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final users = <String, String>{};

    for (var key in keys) {
      if (key.endsWith('-name')) {
        final email = key.replaceAll('-name', '');
        final name = prefs.getString(key) ?? '';
        users[email] = name;
      }
    }
    return users;
  }
}
