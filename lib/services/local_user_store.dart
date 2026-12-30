import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalUserStore {
  static const String _usersKey = 'kenz_users';
  static const String _sessionKey = 'kenz_session_email';

  static String _hash(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  static Future<List<Map<String, dynamic>>> _readUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return [];
    }
    final List<Map<String, dynamic>> users = [];
    for (final item in decoded) {
      users.add(Map<String, dynamic>.from(item as Map));
    }
    return users;
  }

  static Future<void> _writeUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  static Future<void> register(Map<String, dynamic> userData) async {
    final email = (userData['email'] ?? '').toString().trim().toLowerCase();
    final password = (userData['password'] ?? '').toString();

    if (email.isEmpty) {
      throw Exception('Enter your email first');
    }
    if (password.length < 6) {
      throw Exception('The password must be 6 characters or longer');
    }

    final users = await _readUsers();
    for (final user in users) {
      if ((user['email'] ?? '').toString().toLowerCase() == email) {
        throw Exception('An account with this email already exists');
      }
    }

    final newUser = Map<String, dynamic>.from(userData);
    newUser['email'] = email;
    newUser['passwordHash'] = _hash(password);
    newUser.remove('password');

    users.add(newUser);
    await _writeUsers(users);
    await saveSession(email);
  }

  static Future<Map<String, dynamic>> signIn(
    String email,
    String password,
  ) async {
    final normalized = email.trim().toLowerCase();
    final users = await _readUsers();

    Map<String, dynamic>? found;
    for (final user in users) {
      if ((user['email'] ?? '').toString().toLowerCase() == normalized) {
        found = user;
      }
    }

    if (found == null) {
      throw Exception(
        'There is no account with this email, create a new account.',
      );
    }
    if (found['passwordHash'] != _hash(password)) {
      throw Exception('Incorrect password.');
    }

    await saveSession(normalized);
    final user = Map<String, dynamic>.from(found);
    user.remove('passwordHash');
    return user;
  }

  static Future<void> saveSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, email.toLowerCase());
  }

  static Future<Map<String, dynamic>?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionKey);
    if (email == null || email.isEmpty) {
      return null;
    }

    final users = await _readUsers();
    for (final user in users) {
      if ((user['email'] ?? '').toString().toLowerCase() ==
          email.toLowerCase()) {
        final copy = Map<String, dynamic>.from(user);
        copy.remove('passwordHash');
        return copy;
      }
    }
    return null;
  }

  static Future<void> updateUser(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionEmail = (prefs.getString(_sessionKey) ?? '').toLowerCase();
    if (sessionEmail.isEmpty) {
      return;
    }

    final users = await _readUsers();
    int index = -1;
    for (int i = 0; i < users.length; i++) {
      if ((users[i]['email'] ?? '').toString().toLowerCase() == sessionEmail) {
        index = i;
      }
    }
    if (index == -1) {
      return;
    }

    final updated = Map<String, dynamic>.from(userData);
    updated.remove('password');
    updated['passwordHash'] = users[index]['passwordHash'];
    final newEmail = (updated['email'] ?? '').toString().trim().toLowerCase();
    updated['email'] = newEmail;

    users[index] = updated;
    await _writeUsers(users);

    if (newEmail.isNotEmpty && newEmail != sessionEmail) {
      await saveSession(newEmail);
    }
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
