import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform channel bridge for native Android FLAG_SECURE & iOS UIScreen.captured
class NativeSecurityService {
  static const MethodChannel _iosMethodChannel =
      MethodChannel('com.aspiron.security/capture');
  static const EventChannel _iosEventChannel =
      EventChannel('com.aspiron.security/capture_events');
  static const MethodChannel _androidSecurityChannel =
      MethodChannel('com.aspiron.security/native');

  final StreamController<bool> _captureStatusController =
      StreamController<bool>.broadcast();

  Stream<bool> get captureStatusStream => _captureStatusController.stream;

  NativeSecurityService() {
    _initChannelListeners();
  }

  void _initChannelListeners() {
    if (!kIsWeb && Platform.isIOS) {
      // Listen to native iOS UIScreen.capturedDidChangeNotification stream
      _iosEventChannel.receiveBroadcastStream().listen(
        (event) {
          final isCaptured = event as bool? ?? false;
          debugPrint('[NativeSecurity] iOS Screen Capture Status changed: $isCaptured');
          _captureStatusController.add(isCaptured);
        },
        onError: (error) {
          debugPrint('[NativeSecurity] Error receiving iOS capture events: $error');
        },
      );
    }
  }

  /// Check current iOS capture status synchronously
  Future<bool> isScreenCaptured() async {
    if (kIsWeb || !Platform.isIOS) return false;
    try {
      final bool? isCaptured =
          await _iosMethodChannel.invokeMethod<bool>('isCaptured');
      return isCaptured ?? false;
    } catch (e) {
      debugPrint('[NativeSecurity] Failed to check iOS screen capture: $e');
      return false;
    }
  }

  /// Check Android FLAG_SECURE status
  Future<bool> isAndroidScreenSecured() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final bool? isSecured =
          await _androidSecurityChannel.invokeMethod<bool>('isScreenSecured');
      return isSecured ?? true;
    } catch (e) {
      debugPrint('[NativeSecurity] Failed to check Android secure flag: $e');
      return true;
    }
  }

  void dispose() {
    _captureStatusController.close();
  }
}

/// Riverpod Provider for Native Security Service
final nativeSecurityServiceProvider = Provider<NativeSecurityService>((ref) {
  final service = NativeSecurityService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Riverpod StreamProvider for iOS Screen Recording / Mirroring Status
final screenCaptureStreamProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(nativeSecurityServiceProvider);
  return service.captureStatusStream;
});
