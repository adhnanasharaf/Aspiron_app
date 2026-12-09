import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../../features/auth/data/token_storage.dart';
import 'auth_interceptor.dart';

/// Dio Client with custom interceptors and simulated backend mock capability
class DioClient {
  late final Dio _dio;
  final TokenStorage _tokenStorage;
  final bool enableMocking;

  DioClient({
    required TokenStorage tokenStorage,
    this.enableMocking = false,
    OnSessionRevokedCallback? onSessionRevoked,
  }) : _tokenStorage = tokenStorage {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
      ),
    );

    // 1. Auth & Session Interceptor
    _dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: _tokenStorage,
        onSessionRevoked: onSessionRevoked,
      ),
    );

    // 2. Mock Backend Interceptor (Provides realistic Kerala PSC data for offline / standalone execution)
    if (enableMocking) {
      _dio.interceptors.add(_MockBackendInterceptor());
    }
  }

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.get<T>(path, queryParameters: queryParameters, options: options);
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.post<T>(path, data: data, queryParameters: queryParameters, options: options);
  }
}

/// Simulated Backend Interceptor for self-contained execution
class _MockBackendInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final path = options.path;

    // Simulate Auth Login
    if (path.contains(ApiEndpoints.login)) {
      final data = options.data as Map<String, dynamic>? ?? {};
      final phone = data['phone'] as String? ?? '';
      final password = data['password'] as String? ?? '';

      if (phone == '9876543210' && password == 'wrong') {
        return handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 401,
              data: {
                'success': false,
                'error_code': ApiErrorCodes.invalidCredentials,
                'message': 'Invalid phone number or password.',
              },
            ),
          ),
        );
      }

      // Successful Login Response
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'success': true,
            'message': 'Login successful',
            'data': {
              'token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.aspiron_sample_token',
              'session_id': 'sess_kpsc_hi_98765',
              'user': {
                'id': 'usr_kpsc_1002',
                'name': 'Adhnan M.',
                'phone': phone.isEmpty ? '9847123456' : phone,
                'email': 'aspirant@aspiron.app',
                'enrolled_batch_id': 'batch_kpsc_hi_2026',
                'batch_name': 'Kerala PSC Health Inspector Regular 2026',
                'batch_code': 'HI-REG-2026',
              }
            }
          },
        ),
      );
    }

    // Heartbeat Mock Response
    if (path.contains(ApiEndpoints.heartbeat)) {
      // Return 200 OK Heartbeat
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'success': true,
            'message': 'Heartbeat active',
            'timestamp': DateTime.now().toIso8601String(),
          },
        ),
      );
    }

    // Pass through by default
    return handler.next(options);
  }
}
