import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/security_service.dart';

// Provider untuk manage state aplikasi (mode aktif/nonaktif)
class AppStateProvider extends ChangeNotifier {
  bool _isModeActive = false;
  
  bool get isModeActive => _isModeActive;

  AppStateProvider() {
    loadState();
  }

  // Aktifkan semua fitur keamanan
  Future<void> enableMode() async {
    if (_isModeActive) return;

    _isModeActive = true;
    await SecurityService.enableSecurity();
    await _saveState();
    notifyListeners();
  }

  // Nonaktifkan semua fitur keamanan
  Future<void> disableMode() async {
    if (!_isModeActive) return;

    _isModeActive = false;
    await SecurityService.disableSecurity();
    await _saveState();
    notifyListeners();
  }

  // Simpan state ke local storage
  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isModeActive', _isModeActive);
  }

  // Load state dari local storage
  Future<void> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    _isModeActive = prefs.getBool('isModeActive') ?? false;

    // // Restore security layer jika mode masih aktif
    // if (_isModeActive) {
    //   await SecurityService.enableSecurity();
    // }

    notifyListeners();
  }
}
