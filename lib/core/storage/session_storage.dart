import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists workspace URL, non-sensitive cached snapshot, and the bearer session
/// token in secure platform storage. Passwords are NEVER persisted.
abstract class SessionStorage {
  Future<String?> readSessionToken();
  Future<void> writeSessionToken(String token);
  Future<void> deleteSessionToken();

  Future<String?> readServerUrl();
  Future<void> writeServerUrl(String url);

  Future<String?> readCachedWorkspaceJson();
  Future<void> writeCachedWorkspaceJson(String json);

  /// Clears session credentials and user-scoped cached workspace data on
  /// explicit sign-out or account removal while keeping the saved server URL
  /// unless [clearServerUrl] is explicitly requested.
  Future<void> clearSessionAndCache({bool clearServerUrl = false});
}

class PlatformSessionStorage implements SessionStorage {
  PlatformSessionStorage({FlutterSecureStorage? secureStorage})
      : _secure = secureStorage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'wtmg_session_token';
  static const String _serverUrlKey = 'wtmg_server_url';
  static const String _cachedWorkspaceKey = 'wtmg_cached_workspace_json';

  final FlutterSecureStorage _secure;
  final Map<String, String> _fallbackMemory = {};

  @override
  Future<String?> readSessionToken() async {
    try {
      return await _secure.read(key: _tokenKey);
    } on MissingPluginException {
      return _fallbackMemory[_tokenKey];
    } on PlatformException {
      return _fallbackMemory[_tokenKey];
    }
  }

  @override
  Future<void> writeSessionToken(String token) async {
    _fallbackMemory[_tokenKey] = token;
    try {
      await _secure.write(key: _tokenKey, value: token);
    } on MissingPluginException {
      // Headless widget tests without registered platform channels.
    } on PlatformException {
      // Ignore secure-storage platform error in headless environments.
    }
  }

  @override
  Future<void> deleteSessionToken() async {
    _fallbackMemory.remove(_tokenKey);
    try {
      await _secure.delete(key: _tokenKey);
    } on MissingPluginException {
      // Ignore.
    } on PlatformException {
      // Ignore.
    }
  }

  @override
  Future<String?> readServerUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_serverUrlKey);
    } on MissingPluginException {
      return _fallbackMemory[_serverUrlKey];
    } on PlatformException {
      return _fallbackMemory[_serverUrlKey];
    }
  }

  @override
  Future<void> writeServerUrl(String url) async {
    final normalized = url.trim();
    if (normalized.isEmpty) {
      _fallbackMemory.remove(_serverUrlKey);
    } else {
      _fallbackMemory[_serverUrlKey] = normalized;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      if (normalized.isEmpty) {
        await prefs.remove(_serverUrlKey);
      } else {
        await prefs.setString(_serverUrlKey, normalized);
      }
    } on MissingPluginException {
      // Ignore.
    } on PlatformException {
      // Ignore.
    }
  }

  @override
  Future<String?> readCachedWorkspaceJson() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_cachedWorkspaceKey);
    } on MissingPluginException {
      return _fallbackMemory[_cachedWorkspaceKey];
    } on PlatformException {
      return _fallbackMemory[_cachedWorkspaceKey];
    }
  }

  @override
  Future<void> writeCachedWorkspaceJson(String json) async {
    _fallbackMemory[_cachedWorkspaceKey] = json;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cachedWorkspaceKey, json);
    } on MissingPluginException {
      // Ignore.
    } on PlatformException {
      // Ignore.
    }
  }

  @override
  Future<void> clearSessionAndCache({bool clearServerUrl = false}) async {
    await deleteSessionToken();
    _fallbackMemory.remove(_cachedWorkspaceKey);
    if (clearServerUrl) _fallbackMemory.remove(_serverUrlKey);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cachedWorkspaceKey);
      if (clearServerUrl) {
        await prefs.remove(_serverUrlKey);
      }
    } on MissingPluginException {
      // Ignore.
    } on PlatformException {
      // Ignore.
    }
  }
}

class MemorySessionStorage implements SessionStorage {
  MemorySessionStorage({
    String? initialToken,
    String? initialServerUrl,
    String? initialCachedWorkspaceJson,
  })  : _token = initialToken,
        _serverUrl = initialServerUrl,
        _cachedJson = initialCachedWorkspaceJson;

  String? _token;
  String? _serverUrl;
  String? _cachedJson;

  @override
  Future<String?> readSessionToken() async => _token;

  @override
  Future<void> writeSessionToken(String token) async => _token = token;

  @override
  Future<void> deleteSessionToken() async => _token = null;

  @override
  Future<String?> readServerUrl() async => _serverUrl;

  @override
  Future<void> writeServerUrl(String url) async =>
      _serverUrl = url.trim().isEmpty ? null : url.trim();

  @override
  Future<String?> readCachedWorkspaceJson() async => _cachedJson;

  @override
  Future<void> writeCachedWorkspaceJson(String json) async => _cachedJson = json;

  @override
  Future<void> clearSessionAndCache({bool clearServerUrl = false}) async {
    _token = null;
    _cachedJson = null;
    if (clearServerUrl) _serverUrl = null;
  }
}
