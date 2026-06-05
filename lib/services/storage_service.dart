import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_item.dart';

/// Handles all SharedPreferences-based persistence for the app.
class StorageService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  // ──────────────────────────────────────────────
  // User persistence
  // ──────────────────────────────────────────────

  Future<Map<String, String>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value.toString()));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveUsers(Map<String, String> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, json.encode(users));
  }

  Future<String?> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  Future<void> saveCurrentUser(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, username);
  }

  Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // ──────────────────────────────────────────────
  // Task persistence
  // ──────────────────────────────────────────────

  Future<List<TaskItem>> loadTasks(String username) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tasksKey(username));
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = json.decode(raw) as List<dynamic>;
      return decoded
          .map((item) =>
              TaskItem.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(String username, List<TaskItem> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _tasksKey(username),
      json.encode(tasks.map((task) => task.toJson()).toList()),
    );
  }

  Future<void> initializeTaskStorage(String username) async {
    final existing = await loadTasks(username);
    if (existing.isEmpty) {
      await saveTasks(username, []);
    }
  }

  String _tasksKey(String username) => 'tasks_$username';
}
