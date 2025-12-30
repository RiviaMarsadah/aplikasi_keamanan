import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/activity_log.dart';
import '../models/violation.dart';

class ActivityMonitorService {
  static final ActivityMonitorService _instance = ActivityMonitorService._internal();
  factory ActivityMonitorService() => _instance;
  ActivityMonitorService._internal();

  DateTime? _exitTime;
  Timer? _violationTimer;
  final List<ActivityLog> _activityLogs = [];
  final List<Violation> _violations = [];
  bool _isAppInBackground = false;
  
  int _exitCount = 0;
  int _violationCount = 0;
  
  // Callbacks
  Function(int)? onExitCountChanged;
  Function(int)? onViolationCountChanged;
  Function(Violation)? onViolationDetected;
  Function()? onAutoStop;

  int get exitCount => _exitCount;
  int get violationCount => _violationCount;
  List<ActivityLog> get activityLogs => List.unmodifiable(_activityLogs);
  List<Violation> get violations => List.unmodifiable(_violations);

  // Setters for restoring state
  set exitCount(int value) => _exitCount = value;
  set violationCount(int value) => _violationCount = value;

  void handleLifecycleChange(AppLifecycleState state) {
    debugPrint('ActivityMonitorService: Lifecycle changed to $state, isInBackground: $_isAppInBackground');
    
    // Handle app going to background
    if (state == AppLifecycleState.paused || 
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      // Hanya catat exit jika belum dalam background (menghindari multiple triggers)
      if (!_isAppInBackground && _exitTime == null) {
        _isAppInBackground = true;
        _onAppExit();
      }
    } 
    // Handle app coming to foreground
    else if (state == AppLifecycleState.resumed) {
      debugPrint('ActivityMonitorService: App resumed, isInBackground: $_isAppInBackground, exitTime: $_exitTime');
      // Jika sebelumnya dalam background, handle return
      if (_isAppInBackground && _exitTime != null) {
        _isAppInBackground = false;
        _onAppReturn();
      } else if (_exitTime != null) {
        // Jika ada exit time tapi tidak dalam background, tetap handle return
        debugPrint('ActivityMonitorService: Exit time exists but not in background, handling return anyway');
        _isAppInBackground = false;
        _onAppReturn();
      }
    }
  }

  /// Trigger exit secara manual (untuk back button)
  void triggerManualExit() {
    debugPrint('ActivityMonitorService: Manual exit triggered, isInBackground: $_isAppInBackground, exitTime: $_exitTime');
    if (!_isAppInBackground && _exitTime == null) {
      _isAppInBackground = true;
      _onAppExit();
      debugPrint('ActivityMonitorService: Manual exit recorded, exitTime: $_exitTime');
    } else {
      debugPrint('ActivityMonitorService: Manual exit ignored (already in background or exit time exists)');
    }
  }

  void _onAppExit() {
    _exitTime = DateTime.now();
    debugPrint('App exited at: $_exitTime');
    _startViolationTimer();
  }

  void _onAppReturn() {
    if (_exitTime == null) {
      debugPrint('Return detected but no exit time recorded');
      return;
    }

    final returnTime = DateTime.now();
    final duration = returnTime.difference(_exitTime!);
    
    debugPrint('App returned after: ${duration.inSeconds} seconds');
    
    // Log activity
    _activityLogs.add(ActivityLog(
      timestamp: returnTime,
      duration: duration,
      type: 'return',
    ));

    // SELALU increment exit count ketika kembali (tidak peduli durasinya)
    _exitCount++;
    debugPrint('Exit count incremented to: $_exitCount');
    onExitCountChanged?.call(_exitCount);

    // Check if violation occurred (> 10 seconds)
    if (duration.inSeconds > 10) {
      debugPrint('Violation detected! Duration: ${duration.inSeconds} seconds');
      final violation = Violation(
        timestamp: returnTime,
        duration: duration,
      );
      _violations.add(violation);
      _violationCount++;
      debugPrint('Violation count incremented to: $_violationCount');
      onViolationCountChanged?.call(_violationCount);
      onViolationDetected?.call(violation);

      // Auto stop if violation count >= 3
      if (_violationCount >= 3) {
        debugPrint('Auto stop triggered: 3 violations reached');
        onAutoStop?.call();
      }
    }

    _stopViolationTimer();
    _exitTime = null;
    
    // Notify bahwa state berubah (untuk trigger save state di provider)
    // Exit time sudah null, jadi akan di-clear dari storage saat save
  }

  void _startViolationTimer() {
    _stopViolationTimer();
    _violationTimer = Timer(const Duration(seconds: 10), () {
      // If still in background after 10 seconds, mark as violation when return
      // This is handled in _onAppReturn
    });
  }

  void _stopViolationTimer() {
    _violationTimer?.cancel();
    _violationTimer = null;
  }

  void reset() {
    _exitCount = 0;
    _violationCount = 0;
    _activityLogs.clear();
    _violations.clear();
    _stopViolationTimer();
    _exitTime = null;
    _isAppInBackground = false;
    onExitCountChanged?.call(0);
    onViolationCountChanged?.call(0);
  }

  // Getter untuk exit time (untuk save state)
  DateTime? get exitTime => _exitTime;

  // Method untuk restore exit time (setelah app restart)
  void restoreExitTime(DateTime? exitTime) {
    if (exitTime != null) {
      _exitTime = exitTime;
      _isAppInBackground = true;
      debugPrint('ActivityMonitorService: Exit time restored: $_exitTime');
    }
  }
}

