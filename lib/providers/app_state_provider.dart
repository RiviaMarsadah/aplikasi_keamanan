import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/security_service.dart';
import '../services/activity_monitor_service.dart';
import '../models/violation.dart';

class AppStateProvider extends ChangeNotifier {
  bool _isModeActive = false;
  int _exitCount = 0;
  int _violationCount = 0;

  final ActivityMonitorService _activityMonitor = ActivityMonitorService();
  
  // Callback untuk menampilkan dialog violation (akan di-set dari HomeScreen)
  Function(Violation)? onViolationDetectedCallback;
  // Callback untuk menampilkan dialog auto-stop (akan di-set dari HomeScreen)
  Function()? onAutoStopCallback;

  bool get isModeActive => _isModeActive;
  int get exitCount => _exitCount;
  int get violationCount => _violationCount;

  AppStateProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadState();
    
    // Setup callbacks
    _activityMonitor.onExitCountChanged = (count) {
      _exitCount = count;
      _saveState();
      notifyListeners();
    };

    _activityMonitor.onViolationCountChanged = (count) {
      _violationCount = count;
      _saveState();
      notifyListeners();
    };

    _activityMonitor.onViolationDetected = (violation) {
      // Trigger dialog via callback (akan di-set dari HomeScreen)
      if (onViolationDetectedCallback != null) {
        onViolationDetectedCallback!(violation);
      }
    };

    _activityMonitor.onAutoStop = () async {
      await disableMode();
      // Trigger dialog via callback (akan di-set dari HomeScreen)
      if (onAutoStopCallback != null) {
        onAutoStopCallback!();
      }
    };
  }

  Future<void> enableMode() async {
    if (_isModeActive) return;

    _isModeActive = true;
    await SecurityService.enableSecurity();
    _activityMonitor.reset();
    _exitCount = 0;
    _violationCount = 0;
    await _saveState();
    notifyListeners();
  }

  Future<void> disableMode() async {
    if (!_isModeActive) return;

    _isModeActive = false;
    await SecurityService.disableSecurity();
    await _saveState();
    notifyListeners();
  }

  void handleLifecycleChange(AppLifecycleState state) {
    debugPrint('AppStateProvider: Lifecycle changed to $state, Mode active: $_isModeActive');
    if (_isModeActive) {
      _activityMonitor.handleLifecycleChange(state);
    } else {
      debugPrint('Mode is not active, ignoring lifecycle change');
    }
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isModeActive', _isModeActive);
    await prefs.setInt('exitCount', _exitCount);
    await prefs.setInt('violationCount', _violationCount);
    
    // Simpan exit time jika ada (untuk recovery setelah terminate)
    final exitTime = _activityMonitor.exitTime;
    if (exitTime != null) {
      await prefs.setString('exitTime', exitTime.toIso8601String());
    } else {
      await prefs.remove('exitTime');
    }
  }

  Future<void> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    _isModeActive = prefs.getBool('isModeActive') ?? false;
    _exitCount = prefs.getInt('exitCount') ?? 0;
    _violationCount = prefs.getInt('violationCount') ?? 0;

    // Restore activity monitor state
    _activityMonitor.exitCount = _exitCount;
    _activityMonitor.violationCount = _violationCount;

    // Restore exit time jika ada (untuk recovery setelah terminate)
    final exitTimeString = prefs.getString('exitTime');
    if (exitTimeString != null) {
      try {
        final exitTime = DateTime.parse(exitTimeString);
        _activityMonitor.restoreExitTime(exitTime);
        debugPrint('AppStateProvider: Exit time restored from storage: $exitTime');
      } catch (e) {
        debugPrint('AppStateProvider: Error parsing exit time: $e');
        await prefs.remove('exitTime');
      }
    }

    // Re-enable security if mode was active
    if (_isModeActive) {
      await SecurityService.enableSecurity();
    }

    notifyListeners();
  }

  Future<void> resetCounts() async {
    _exitCount = 0;
    _violationCount = 0;
    _activityMonitor.exitCount = 0;
    _activityMonitor.violationCount = 0;
    await _saveState();
    notifyListeners();
  }
}
