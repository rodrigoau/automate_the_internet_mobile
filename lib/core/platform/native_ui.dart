import 'package:flutter/services.dart';

/// Bridge to native Android widgets implemented in `MainActivity.kt`.
/// Toasts and native dialogs are real Android views (not Flutter-rendered),
/// so they are located differently by Appium (e.g. `//android.widget.Toast`,
/// `android:id/button1`).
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
}
