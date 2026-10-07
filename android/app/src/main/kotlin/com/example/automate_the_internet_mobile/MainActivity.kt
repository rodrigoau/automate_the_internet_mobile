package com.example.automate_the_internet_mobile

import android.app.AlertDialog
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Exposes real native Android UI (Toast and AlertDialog) to Flutter so the app
 * can practice automating native views next to Flutter-rendered ones.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "showToast" -> {
                        val message = call.argument<String>("message") ?: ""
                        Toast.makeText(this, message, Toast.LENGTH_LONG).show()
                        result.success(null)
                    }
                    "showNativeDialog" -> {
                        AlertDialog.Builder(this)
                            .setTitle(call.argument<String>("title") ?: "")
                            .setMessage(call.argument<String>("message") ?: "")
                            .setPositiveButton("OK") { _, _ -> result.success(true) }
                            .setNegativeButton("Cancel") { _, _ -> result.success(false) }
                            .setOnCancelListener { result.success(null) }
                            .show()
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private companion object {
        const val CHANNEL = "automate_the_internet/native"
    }
}
