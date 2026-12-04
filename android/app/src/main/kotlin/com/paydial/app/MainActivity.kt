package com.paydial.app

import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    companion object {
        private const val PRIVACY_CHANNEL_NAME = "com.paydial.app/privacy"
        private const val SECURITY_CHANNEL_NAME = "com.paydial.app/security"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Keep balances out of the recent-apps thumbnail while still allowing
        // the user's own screenshots (unlike FLAG_SECURE). Android 13+ only;
        // older versions rely on the Flutter-side privacy cover.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PRIVACY_CHANNEL_NAME)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isRecentsPreviewHiddenNatively" ->
                        result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURITY_CHANNEL_NAME)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "elapsedRealtimeMs" -> result.success(SystemClock.elapsedRealtime())
                    else -> result.notImplemented()
                }
            }
    }
}
