import 'package:flutter/material.dart';

import '../automation/test_id.dart';
import '../theme/app_theme.dart';

/// Card with a title used to group a practice scenario.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.id,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final card = Card(
      child: Padding(
        padding: Gaps.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: textTheme.titleMedium),
            if (subtitle != null) ...[
              const SizedBox(height: Gaps.xs),
              Text(
                subtitle!,
                style: textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: Gaps.md),
            child,
          ],
        ),
      ),
    );
    return id == null ? card : card.testId(id!);
  }
}

/// Primary action that swaps its label for a spinner while [isLoading].
/// The button is disabled while loading, so tests can wait on `enabled`.
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.id,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String id;
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (isLoading) {
      content = const SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          semanticsLabel: 'Loading',
        ),
      );
    } else if (icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          const SizedBox(width: Gaps.sm),
          Text(label),
        ],
      );
    } else {
      content = Text(label);
    }
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: content,
    ).actionId(id);
  }
}

enum MessageType { success, error, info, warning }

/// Inline feedback banner (success/error/info) with an automation id.
class StatusMessage extends StatelessWidget {
  const StatusMessage({
    super.key,
    required this.id,
    required this.message,
    this.type = MessageType.info,
  });

  final String id;
  final String message;
  final MessageType type;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground, icon) = switch (type) {
      MessageType.success => (
        Colors.green.withValues(alpha: 0.15),
        Colors.green.shade800,
        Icons.check_circle_outline,
      ),
      MessageType.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline,
      ),
      MessageType.warning => (
        Colors.amber.withValues(alpha: 0.2),
        Colors.brown.shade800,
        Icons.warning_amber_outlined,
      ),
      MessageType.info => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.info_outline,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: Gaps.sm),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: foreground),
            ).testId(id),
          ),
        ],
      ),
    );
  }
}

/// "Label: value" row whose value carries the id, handy for assertions.
class ValueReadout extends StatelessWidget {
  const ValueReadout({
    super.key,
    required this.id,
    required this.label,
    required this.value,
  });

  final String id;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: Gaps.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: textTheme.bodyMedium),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ).testId(id),
          ),
        ],
      ),
    );
  }
}

/// Centered error state with a retry action.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.idPrefix,
    required this.message,
    required this.onRetry,
  });

  final String idPrefix;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Gaps.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 56,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: Gaps.md),
            Text(
              message,
              textAlign: TextAlign.center,
            ).testId('${idPrefix}_error_message'),
            const SizedBox(height: Gaps.md),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ).actionId('${idPrefix}_retry_button'),
          ],
        ),
      ),
    );
  }
}

extension SnackBarContext on BuildContext {
  void showSnack(String message, {String id = 'snackbar_message'}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message).testId(id)));
  }
}
