import 'dart:async';
import 'package:flutter/foundation.dart';
import '../constants/api_endpoints.dart';
import 'dio_client.dart';

/// Background Playback Heartbeat Service (Pings server every 60s during video sessions)
class SessionHeartbeatService {
  final DioClient _dioClient;
  Timer? _timer;
  bool _isRunning = false;
  final VoidCallback? onSessionTerminated;

  SessionHeartbeatService({
    required DioClient dioClient,
    this.onSessionTerminated,
  }) : _dioClient = dioClient;

  bool get isRunning => _isRunning;

  /// Start periodic 60s heartbeat
  void start() {
    if (_isRunning) return;
    _isRunning = true;
    debugPrint('[Heartbeat] Starting session heartbeat service (interval: 60s)');
    
    // Ping immediately on start
    _pingHeartbeat();

    // Schedule 60-second periodic timer
    _timer = Timer.periodic(const Duration(seconds: 60), (_) {
      _pingHeartbeat();
    });
  }

  /// Stop heartbeat when video stops or user exits screen
  void stop() {
    if (!_isRunning) return;
    debugPrint('[Heartbeat] Stopping session heartbeat service');
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }

  Future<void> _pingHeartbeat() async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.heartbeat,
        data: {
          'timestamp': DateTime.now().toUtc().toIso8601String(),
          'client': 'flutter_mobile',
        },
      );

      if (response.statusCode == 200) {
        debugPrint('[Heartbeat] Ping success: ${response.data}');
      }
    } catch (e) {
      debugPrint('[Heartbeat] Heartbeat check failed or rejected: $e');
      // If Dio 401 occurs, AuthInterceptor handles redirection and onSessionTerminated
      onSessionTerminated?.call();
    }
  }

  void dispose() {
    stop();
  }
}
