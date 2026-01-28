import 'package:flutter/services.dart';

// Service untuk komunikasi dengan native Android (via MethodChannel)
class SecurityService {
  static const MethodChannel _channel = MethodChannel('security_channel');

  // Aktifkan semua fitur keamanan
  static Future<void> enableSecurity() async {
    try {
      await _channel.invokeMethod('enableSecureFlag'); // Blok screenshot/recording
      await _channel.invokeMethod('disableMultiWindow'); // Cegah split screen
      await _channel.invokeMethod('enableScreenPinning'); // Kiosk mode
    } catch (e) {
      // Beberapa device mungkin tidak support semua fitur
    }
  }

  // Nonaktifkan semua fitur keamanan
  static Future<void> disableSecurity() async {
    try {
      await _channel.invokeMethod('disableSecureFlag');
      await _channel.invokeMethod('enableMultiWindow');
      await _channel.invokeMethod('disableScreenPinning');
    } catch (e) {
      // Abaikan error
    }
  }
}
