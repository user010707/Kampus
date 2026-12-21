import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/user.dart';
import 'api_client.dart';

/// Who is logged in. The token is kept on the device, so the user stays
/// logged in after closing the app (tokens last 7 days).
class Session {
  Session._();

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  /// The logged-in user, or null. Screens can listen to it.
  static final ValueNotifier<AppUser?> user = ValueNotifier(null);

  static bool get isLoggedIn => ApiClient.instance.token != null;

  /// Reads a saved login, if any. Call once when the app starts.
  static Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final userJson = prefs.getString(_userKey);
    if (token == null || userJson == null) return;
    try {
      user.value = AppUser.fromJson(
        jsonDecode(userJson) as Map<String, dynamic>,
      );
      ApiClient.instance.token = token;
    } catch (_) {
      await clear();
    }
  }

  /// Saves the `{token, user}` answer of log in or sign-up.
  static Future<AppUser> start(Map<String, dynamic> response) async {
    final token = response['token'] as String;
    final newUser = AppUser.fromJson(response['user'] as Map<String, dynamic>);
    ApiClient.instance.token = token;
    user.value = newUser;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(newUser.toJson()));
    return newUser;
  }

  /// Keeps the saved user in step after the profile is edited.
  static Future<void> updateUser({String? fullName, String? studentId}) async {
    final current = user.value;
    if (current == null) return;
    final updated = current.copyWith(fullName: fullName, studentId: studentId);
    user.value = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(updated.toJson()));
  }

  /// Logging out only forgets the token. There is no logout endpoint.
  static Future<void> clear() async {
    ApiClient.instance.token = null;
    user.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  /// The first screen after log in: the club side for representatives.
  static String homeRoute(AppUser user) =>
      user.isClubRepresentative ? '/club/overview' : '/discover';
}
