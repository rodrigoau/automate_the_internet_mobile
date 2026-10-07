import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'app.dart';
import 'core/di/app_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Flutter only builds its accessibility tree when an accessibility service
  // asks for it. Forcing it on keeps every element visible to UiAutomator2
  // (Appium) from the very first frame.
  SemanticsBinding.instance.ensureSemantics();
  runApp(AutomateTheInternetApp(services: AppServices()));
}
