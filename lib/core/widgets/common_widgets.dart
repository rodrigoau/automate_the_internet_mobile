import 'package:flutter/material.dart';

import '../automation/test_id.dart';
import '../theme/app_theme.dart';

/// Rounded tile with a tinted background behind an icon.
class AccentIcon extends StatelessWidget {
  const AccentIcon({super.key, required this.icon, this.color, this.size = 44});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = color ?? Theme.of(context).colorScheme.primary;
    // Lighten the accent on dark surfaces so it keeps enough contrast.
    final accent = isDark ? Color.lerp(base, Colors.white, 0.35)! : base;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: accent, size: size * 0.55),
    );
  }
}

/// Card with a title used to group a practice scenario.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.id,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final String? id;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.titleMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
    final card = Card(
      child: Padding(
        padding: Gaps.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (icon == null)
              heading
            else
              Row(
                children: [
                  AccentIcon(icon: icon!, size: 36),
                  const SizedBox(width: 12),
                  Expanded(child: heading),
                ],
              ),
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
          Icon(icon, size: 20),
          const SizedBox(width: Gaps.sm),
          Text(label),
        ],
      );
    } else {
      content = Text(label);
    }
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: content,
      ),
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
    final palette = context.palette;
    final (background, foreground, icon) = switch (type) {
      MessageType.success => (
        palette.successContainer,
        palette.onSuccessContainer,
        Icons.check_circle_rounded,
      ),
      MessageType.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_rounded,
      ),
      MessageType.warning => (
        palette.warningContainer,
        palette.onWarningContainer,
        Icons.warning_rounded,
      ),
      MessageType.info => (
        palette.infoContainer,
        palette.onInfoContainer,
        Icons.info_rounded,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: foreground, height: 1.3),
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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: Gaps.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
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
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Gaps.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: scheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: Gaps.md),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: Gaps.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ).testId('${idPrefix}_error_message'),
            const SizedBox(height: Gaps.md),
            FilledButton.tonalIcon(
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

/// Centered empty state (no results, empty cart…).
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.id,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String id;
  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Gaps.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AccentIcon(icon: icon, size: 72),
            const SizedBox(height: Gaps.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ).testId(id),
            if (message != null) ...[
              const SizedBox(height: Gaps.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
            if (action != null) ...[const SizedBox(height: Gaps.md), action!],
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
