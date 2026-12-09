import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../constants/api_endpoints.dart';
import '../../features/auth/data/token_storage.dart';

/// Global navigator key to allow session ejection from anywhere in the app
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Callback type for session termination
typedef OnSessionRevokedCallback = void Function(String reason);

/// Custom Dio Interceptor for Bearer Token Injection & 401 Session Interception
class AuthInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;
  final OnSessionRevokedCallback? onSessionRevoked;

  AuthInterceptor({
    required TokenStorage tokenStorage,
    this.onSessionRevoked,
  }) : _tokenStorage = tokenStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Read JWT and SessionId from secure storage
    final token = await _tokenStorage.getAccessToken();
    final sessionId = await _tokenStorage.getSessionId();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    if (sessionId != null && sessionId.isNotEmpty) {
      options.headers['X-Session-ID'] = sessionId;
    }
    options.headers['Accept'] = 'application/json';
    options.headers['Content-Type'] = 'application/json';

    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Check if error is HTTP 401 Unauthorized
    if (err.response?.statusCode == 401) {
      final responseData = err.response?.data;
      String errorCode = '';
      String errorMessage = 'Your session has expired. Please log in again.';

      if (responseData is Map<String, dynamic>) {
        errorCode = responseData['error_code'] ?? '';
        if (responseData['message'] != null) {
          errorMessage = responseData['message'];
        }
      }

      // Detect single-active-session violation
      if (errorCode == ApiErrorCodes.sessionTerminatedConcurrentLogin ||
          errorCode == ApiErrorCodes.unauthorized ||
          err.response?.statusCode == 401) {
        
        // 1. Instantly wipe secure tokens
        await _tokenStorage.clearAll();

        // 2. Trigger callback if defined
        final isConcurrent = errorCode == ApiErrorCodes.sessionTerminatedConcurrentLogin;
        final displayReason = isConcurrent
            ? 'You have been logged out because this account was logged in from another device.'
            : errorMessage;

        onSessionRevoked?.call(displayReason);

        // 3. Eject to Login Screen via global navigation
        _ejectToLoginScreen(displayReason);
      }
    }

    return handler.next(err);
  }

  void _ejectToLoginScreen(String reason) {
    final context = rootNavigatorKey.currentContext;
    if (context != null) {
      // Show warning snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            reason,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFFEF4444),
          duration: const Duration(seconds: 5),
        ),
      );

      // Pop all routes and push login
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
  }
}
