import 'package:flutter/widgets.dart';

/// Attaches a stable automation locator to a widget.
///
/// On Android, [Semantics.identifier] is exposed as the native `resource-id`
/// of the accessibility node, so Appium (UiAutomator2) can find the element with
/// `AppiumBy.id("login_submit_button")` or
/// `new UiSelector().resourceId("login_submit_button")`.
///
/// The same id is registered as a [ValueKey] so Flutter-aware drivers
/// (Appium Flutter Integration Driver, integration_test) can use `byValueKey`.
///
/// Use [merge] for interactive widgets that create their own semantics node
/// (buttons, list tiles, chips, dropdowns). It collapses the id and the
/// child's flags (enabled, checked, selected...) into a single node, so
/// attributes like `enabled` are read from the element you located.
/// Leave [merge] off for text fields (so suffix icons stay tappable on their
/// own), plain texts and containers that hold other locatable elements.
class TestId extends StatelessWidget {
  const TestId(this.id, {super.key, required this.child, this.merge = false});

  final String id;
  final Widget child;
  final bool merge;

  @override
  Widget build(BuildContext context) {
    final annotated = Semantics(
      identifier: id,
      child: KeyedSubtree(key: ValueKey<String>(id), child: child),
    );
    return merge ? MergeSemantics(child: annotated) : annotated;
  }
}

extension TestIdExtension on Widget {
  /// Locator for text, text fields and containers.
  Widget testId(String id) => TestId(id, child: this);

  /// Locator for tappable controls; merges the control's state into the node.
  Widget actionId(String id) => TestId(id, merge: true, child: this);
}
