package com.example.automate_the_internet_mobile

import android.Manifest
import android.app.AlertDialog
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Exposes real native Android UI to Flutter so the app can practice
 * automating native views next to Flutter-rendered ones: Toast, AlertDialog,
 * runtime-permission prompts, the share sheet and other apps (browser,
 * dialer, Settings).
 */
class MainActivity : FlutterActivity() {
    private var pendingPermission: Pair<String, MethodChannel.Result>? = null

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
                    "checkPermission" -> {
                        val name = call.argument<String>("permission") ?: ""
                        val permissions = permissionsFor(name)
                        if (permissions == null) {
                            result.success("unsupported")
                        } else {
                            result.success(stateOf(name, permissions))
                        }
                    }
                    "requestPermission" -> {
                        val name = call.argument<String>("permission") ?: ""
                        val permissions = permissionsFor(name)
                        when {
                            permissions == null -> result.success("unsupported")
                            permissions.isEmpty() || isGranted(permissions) ->
                                result.success("granted")
                            pendingPermission != null -> result.error(
                                "BUSY", "Another permission request is running", null,
                            )
                            else -> {
                                pendingPermission = name to result
                                markAsked(name)
                                requestPermissions(permissions, PERMISSION_REQUEST)
                            }
                        }
                    }
                    "share" -> launch(result) {
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, call.argument<String>("text") ?: "")
                        }
                        Intent.createChooser(send, "Share via")
                    }
                    "openUrl" -> launch(result) {
                        Intent(Intent.ACTION_VIEW, Uri.parse(call.argument<String>("url")))
                    }
                    "openAppSettings" -> launch(result) {
                        Intent(
                            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.fromParts("package", packageName, null),
                        )
                    }
                    "dial" -> launch(result) {
                        Intent(Intent.ACTION_DIAL, Uri.parse("tel:" + call.argument<String>("number")))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PERMISSION_REQUEST) return
        val (name, result) = pendingPermission ?: return
        pendingPermission = null
        result.success(stateOf(name, permissionsFor(name) ?: emptyArray()))
    }

    /** Android permissions behind each logical permission. */
    private fun permissionsFor(name: String): Array<String>? = when (name) {
        "camera" -> arrayOf(Manifest.permission.CAMERA)
        // Android 12+ ignores a FINE request unless COARSE is requested too.
        "location" -> arrayOf(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        )
        "notifications" ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                arrayOf(Manifest.permission.POST_NOTIFICATIONS)
            } else {
                emptyArray() // Granted at install time before Android 13.
            }
        else -> null
    }

    private fun isGranted(permissions: Array<String>) = permissions.isEmpty() ||
        permissions.any { checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }

    private fun stateOf(name: String, permissions: Array<String>): String = when {
        isGranted(permissions) -> "granted"
        // Once asked, no rationale means Android will not prompt again.
        wasAsked(name) && permissions.none { shouldShowRequestPermissionRationale(it) } ->
            "permanentlyDenied"
        else -> "denied"
    }

    private fun prefs() = getSharedPreferences("permissions", Context.MODE_PRIVATE)

    private fun wasAsked(name: String) = prefs().getBoolean(name, false)

    private fun markAsked(name: String) = prefs().edit().putBoolean(name, true).apply()

    private fun launch(result: MethodChannel.Result, intent: () -> Intent) {
        try {
            startActivity(intent())
            result.success(null)
        } catch (e: ActivityNotFoundException) {
            result.error("NO_ACTIVITY", e.message, null)
        }
    }

    private companion object {
        const val CHANNEL = "automate_the_internet/native"
        const val PERMISSION_REQUEST = 4242
    }
}
