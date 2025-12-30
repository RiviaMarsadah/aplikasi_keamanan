package com.example.activity_monitor_and_pinalty

import android.os.Build
import android.view.WindowManager
import android.os.Bundle
import android.view.WindowManager.LayoutParams
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "security_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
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
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            disableMultiWindow()
        }
    }

    private fun disableMultiWindow() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LOCKED)
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    private fun enableMultiWindow() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED)
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    private fun enableSecureFlag() {
        window.setFlags(
            LayoutParams.FLAG_SECURE,
            LayoutParams.FLAG_SECURE
        )
    }

    private fun disableSecureFlag() {
        window.clearFlags(LayoutParams.FLAG_SECURE)
    }

    private fun enableScreenPinning() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            try {
                startLockTask()
            } catch (e: Exception) {
                // Screen pinning mungkin tidak tersedia atau memerlukan device admin
                // Fallback: disable back button via WillPopScope di Flutter
            }
        }
    }

    private fun disableScreenPinning() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            try {
                stopLockTask()
            } catch (e: Exception) {
                // Ignore
            }
        }
    }
}
