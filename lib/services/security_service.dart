import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SecurityService {
  static const MethodChannel _channel = MethodChannel('security_channel');

  /// Enable security features: prevent screenshot, screen record, split screen, screen pinning
  static Future<void> enableSecurity() async {
    try {
      // Prevent screenshot and screen recording via native code
      await _channel.invokeMethod('enableSecureFlag');
      
      // Disable split screen and picture-in-picture
      await _channel.invokeMethod('disableMultiWindow');
      
      // Enable screen pinning (kiosk mode)
      await _channel.invokeMethod('enableScreenPinning');
    } catch (e) {
      // Ignore errors for now - some features may not be available on all devices
      debugPrint('Error enabling security: $e');
    }
  }

  /// Disable security features
  static Future<void> disableSecurity() async {
    try {
      // Disable secure flag via native code
      await _channel.invokeMethod('disableSecureFlag');
      
      // Enable multi-window
      await _channel.invokeMethod('enableMultiWindow');
      
      // Disable screen pinning
      await _channel.invokeMethod('disableScreenPinning');
    } catch (e) {
      debugPrint('Error disabling security: $e');
    }
  }
}

