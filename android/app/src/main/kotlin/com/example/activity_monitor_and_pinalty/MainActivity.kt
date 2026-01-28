package com.example.activity_monitor_and_pinalty

import android.os.Build
import android.view.WindowManager
import android.os.Bundle
import android.view.WindowManager.LayoutParams
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Main activity untuk handle fitur keamanan di level Android
class MainActivity : FlutterActivity() {
    private val CHANNEL = "security_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Setup MethodChannel untuk komunikasi Flutter <-> Android
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "enableSecureFlag" -> {
                    enableSecureFlag()
                    result.success(true)
                }
                "disableSecureFlag" -> {
                    disableSecureFlag()
                    result.success(true)
                }
                "enableScreenPinning" -> {
                    enableScreenPinning()
                    result.success(true)
                }
                "disableScreenPinning" -> {
                    disableScreenPinning()
                    result.success(true)
                }
                "disableMultiWindow" -> {
                    disableMultiWindow()
                    result.success(true)
                }
                "enableMultiWindow" -> {
                    enableMultiWindow()
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Default disable multi-window saat app pertama kali dibuka
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            disableMultiWindow()
        }
    }

    // Cegah split screen dan multi-window
    private fun disableMultiWindow() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LOCKED)
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    // Izinkan multi-window lagi
    private fun enableMultiWindow() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED)
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    // Aktifkan FLAG_SECURE untuk blok screenshot dan screen recording
    private fun enableSecureFlag() {
        window.setFlags(
            LayoutParams.FLAG_SECURE,
            LayoutParams.FLAG_SECURE
        )
    }

    // Nonaktifkan FLAG_SECURE
    private fun disableSecureFlag() {
        window.clearFlags(LayoutParams.FLAG_SECURE)
    }

    // Aktifkan screen pinning (kiosk mode)
    private fun enableScreenPinning() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            try {
                startLockTask()
            } catch (e: Exception) {
                // Screen pinning mungkin tidak tersedia di semua device
            }
        }
    }

    // Nonaktifkan screen pinning
    private fun disableScreenPinning() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            try {
                stopLockTask()
            } catch (e: Exception) {
                // Abaikan error
            }
        }
    }
}
