import 'package:flutter/services.dart';

/// Result of a native runtime-permission request.
enum PermissionState { granted, denied, permanentlyDenied, unsupported }

/// Bridge to native Android widgets implemented in `MainActivity.kt`.
/// Toasts, dialogs, permission prompts, the share sheet and other apps are
/// real Android views (not Flutter-rendered), so they are located differently
/// by Appium (e.g. `//android.widget.Toast`, `android:id/button1`,
/// `com.android.permissioncontroller:id/permission_allow_button`).
abstract final class NativeUi {
  static const _channel = MethodChannel('automate_the_internet/native');

  /// Returns false when the platform has no native implementation.
  static Future<bool> showToast(String message) async {
    try {
      await _channel.invokeMethod<void>('showToast', {'message': message});
      return true;
    } on MissingPluginException {
      return false;
    }
  }

  /// Returns true (OK), false (Cancel) or null (dismissed / unsupported).
  static Future<bool?> showDialog({
    required String title,
    required String message,
  }) async {
    try {
      return await _channel.invokeMethod<bool>('showNativeDialog', {
        'title': title,
        'message': message,
      });
    } on MissingPluginException {
      return null;
    }
  }

  /// Current state of a runtime permission without prompting.
  /// [permission] is one of `camera`, `location`, `notifications`.
  static Future<PermissionState> checkPermission(String permission) =>
      _permission('checkPermission', permission);

  /// Shows the system permission prompt (when Android allows it).
  static Future<PermissionState> requestPermission(String permission) =>
      _permission('requestPermission', permission);

  static Future<PermissionState> _permission(
    String method,
    String permission,
  ) async {
    try {
      final result = await _channel.invokeMethod<String>(method, {
        'permission': permission,
      });
      return switch (result) {
        'granted' => PermissionState.granted,
        'permanentlyDenied' => PermissionState.permanentlyDenied,
        'denied' => PermissionState.denied,
        _ => PermissionState.unsupported,
      };
    } on MissingPluginException {
      return PermissionState.unsupported;
    } on PlatformException {
      return PermissionState.unsupported;
    }
  }

  /// Opens the Android share sheet. Returns false when unsupported.
  static Future<bool> share(String text) =>
      _fireAndForget('share', {'text': text});

  /// Opens [url] in the default browser (leaves the app: practice
  /// `activateApp` / context switching).
  static Future<bool> openUrl(String url) =>
      _fireAndForget('openUrl', {'url': url});

  /// Opens this app's page in Android Settings.
  static Future<bool> openAppSettings() =>
      _fireAndForget('openAppSettings', const {});

  /// Opens the dialer with [number] prefilled (no call is placed).
  static Future<bool> dial(String number) =>
      _fireAndForget('dial', {'number': number});

  static Future<bool> _fireAndForget(
    String method,
    Map<String, Object> args,
  ) async {
    try {
      await _channel.invokeMethod<void>(method, args);
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
