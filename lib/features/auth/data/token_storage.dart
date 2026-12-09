import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure Storage Manager for Auth JWT and Active Session IDs
class TokenStorage {
  final FlutterSecureStorage _storage;

  static const String _keyToken = 'aspiron_jwt_token';
  static const String _keySessionId = 'aspiron_session_id';
  static const String _keyUserData = 'aspiron_user_json';

  // In-memory fallback for fast synchronous access & testing
  String? _cachedToken;
  String? _cachedSessionId;

  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  Future<void> saveSession({
    required String token,
    required String sessionId,
    String? userJson,
  }) async {
    _cachedToken = token;
    _cachedSessionId = sessionId;

    try {
      await _storage.write(key: _keyToken, value: token);
      await _storage.write(key: _keySessionId, value: sessionId);
      if (userJson != null) {
        await _storage.write(key: _keyUserData, value: userJson);
      }
    } catch (_) {
      // In-memory cache is active
    }
  }

  Future<String?> getAccessToken() async {
    if (_cachedToken != null) return _cachedToken;
    try {
      _cachedToken = await _storage.read(key: _keyToken);
      return _cachedToken;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getSessionId() async {
    if (_cachedSessionId != null) return _cachedSessionId;
    try {
      _cachedSessionId = await _storage.read(key: _keySessionId);
      return _cachedSessionId;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getUserData() async {
    try {
      return await _storage.read(key: _keyUserData);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAll() async {
    _cachedToken = null;
    _cachedSessionId = null;
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }

  Future<void> clearSession() async {
    await clearAll();
  }
}
