import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/automation/test_id.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

/// Things that get in the way: an entry ad that pops up on its own, a cookie
/// banner covering the Subscribe button (taps are intercepted until it is
/// dismissed), a speed-dial FAB and a long-press context menu.
class OverlaysTab extends StatefulWidget {
  const OverlaysTab({super.key});

  static const adDelay = Duration(milliseconds: 800);

  @override
  State<OverlaysTab> createState() => _OverlaysTabState();
}

class _OverlaysTabState extends State<OverlaysTab> {
  Timer? _adTimer;
  bool _cookieBanner = true;
  String _cookieStatus = 'pending';
  int _subscribeTaps = 0;
  bool _fabOpen = false;
  String _fabAction = 'none';
  String _contextAction = 'none';

  @override
  void initState() {
    super.initState();
    _adTimer = Timer(OverlaysTab.adDelay, _showAd);
  }

  @override
  void dispose() {
    _adTimer?.cancel();
    super.dispose();
  }

  void _showAd() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 140,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.coralAccent, AppColors.amber],
                ),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(
                      Icons.local_offer_rounded,
                      size: 64,
                      color: Colors.white,
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      tooltip: 'Close ad',
                      color: Colors.white,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ).actionId('challenges_ad_close_button'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Gaps.lg),
              child: Column(
                children: [
                  Text(
                    'Summer sale: 30% off',
                    style: Theme.of(context).textTheme.titleLarge,
                  ).testId('challenges_ad_title'),
                  const SizedBox(height: Gaps.sm),
                  const Text(
                    'This modal opens by itself shortly after the tab loads. '
                    'Close it before interacting with the page.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openContextMenu(
    BuildContext context,
    String file,
    Offset position,
  ) async {
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final action = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        position & const Size(1, 1),
        Offset.zero & overlay.size,
      ),
      items: [
        for (final (id, label, icon) in [
          ('open', 'Open', Icons.open_in_new_rounded),
          ('rename', 'Rename', Icons.drive_file_rename_outline_rounded),
          ('share', 'Share', Icons.share_rounded),
          ('delete', 'Delete', Icons.delete_outline_rounded),
        ])
          PopupMenuItem(
            value: id,
            child: Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: Gaps.sm),
                Text(label),
              ],
            ).testId('challenges_context_$id'),
          ),
      ],
    );
    if (action != null && mounted) {
      setState(() => _contextAction = '$action $file');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(Gaps.md, Gaps.md, Gaps.md, 220),
          children: [
            SectionCard(
              title: 'Entry ad',
              subtitle: 'Opens automatically 0.8 s after the tab loads.',
              icon: Icons.local_offer_outlined,
              child: OutlinedButton(
                onPressed: _showAd,
                child: const Text('Show the ad again'),
              ).actionId('challenges_ad_reopen_button'),
            ),
            const SizedBox(height: Gaps.md),
            SectionCard(
              title: 'Cookie banner',
              subtitle:
                  'The banner covers the Subscribe button. Tapping it before '
                  'dismissing the banner hits the banner instead.',
              icon: Icons.cookie_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ValueReadout(
                    id: 'challenges_cookie_status',
                    label: 'Consent',
                    value: _cookieStatus,
                  ),
                  ValueReadout(
                    id: 'challenges_subscribe_count',
                    label: 'Subscribed',
                    value: '$_subscribeTaps',
                  ),
                  const SizedBox(height: Gaps.sm),
                  OutlinedButton(
                    onPressed: _cookieBanner
                        ? null
                        : () => setState(() {
                            _cookieBanner = true;
                            _cookieStatus = 'pending';
                          }),
                    child: const Text('Show banner again'),
                  ).actionId('challenges_cookie_reset_button'),
                ],
              ),
            ),
            const SizedBox(height: Gaps.md),
            SectionCard(
              title: 'Context menu',
              subtitle: 'Long press a file to open its menu.',
              icon: Icons.more_horiz_rounded,
              child: Column(
                children: [
                  for (final file in ['report.pdf', 'photo.png', 'notes.txt'])
                    Builder(
                      builder: (context) => GestureDetector(
                        onLongPressStart: (details) => _openContextMenu(
                          context,
                          file,
                          details.globalPosition,
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.insert_drive_file_rounded),
                          title: Text(file),
                          trailing: const Icon(Icons.touch_app_outlined),
                        ),
                      ).actionId('challenges_file_${file.split('.').first}'),
                    ),
                  ValueReadout(
                    id: 'challenges_context_last_action',
                    label: 'Last action',
                    value: _contextAction,
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gaps.md),
            SectionCard(
              title: 'Speed dial',
              subtitle: 'The floating button (bottom-right) expands a menu.',
              icon: Icons.add_circle_outline_rounded,
              child: ValueReadout(
                id: 'challenges_fab_last_action',
                label: 'Last action',
                value: _fabAction,
              ),
            ),
          ],
        ),
        // Speed dial
        Positioned(
          right: Gaps.md,
          bottom: 92,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (_fabOpen)
                for (final (id, label, icon) in [
                  ('photo', 'Photo', Icons.photo_camera_rounded),
                  ('note', 'Note', Icons.sticky_note_2_rounded),
                  ('task', 'Task', Icons.task_alt_rounded),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gaps.sm),
                    child: FloatingActionButton.extended(
                      heroTag: 'fab_$id',
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                      onPressed: () => setState(() {
                        _fabAction = id;
                        _fabOpen = false;
                      }),
                      icon: Icon(icon),
                      label: Text(label),
                    ).actionId('challenges_fab_$id'),
                  ),
              FloatingActionButton(
                heroTag: 'fab_main',
                tooltip: _fabOpen ? 'Close menu' : 'Open menu',
                onPressed: () => setState(() => _fabOpen = !_fabOpen),
                child: AnimatedRotation(
                  turns: _fabOpen ? 0.125 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.add_rounded),
                ),
              ).actionId('challenges_fab'),
            ],
          ),
        ),
        // Subscribe bar, covered by the cookie banner while it is shown.
        Positioned(
          left: Gaps.md,
          right: Gaps.md,
          bottom: Gaps.md,
          child: FilledButton.icon(
            onPressed: () => setState(() => _subscribeTaps++),
            icon: const Icon(Icons.mark_email_read_rounded),
            label: const Text('Subscribe to newsletter'),
          ).actionId('challenges_subscribe_button'),
        ),
        if (_cookieBanner)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Material(
              elevation: 12,
              color: scheme.inverseSurface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Gaps.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cookie_rounded,
                          color: scheme.inversePrimary,
                        ),
                        const SizedBox(width: Gaps.sm),
                        Expanded(
                          child: Text(
                            'We use cookies to improve your experience.',
                            style: TextStyle(color: scheme.onInverseSurface),
                          ).testId('challenges_cookie_banner'),
                        ),
                      ],
                    ),
                    const SizedBox(height: Gaps.md),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.onInverseSurface,
                              minimumSize: const Size(64, 44),
                            ),
                            onPressed: () => setState(() {
                              _cookieBanner = false;
                              _cookieStatus = 'declined';
                            }),
                            child: const Text('Decline'),
                          ).actionId('challenges_cookie_decline_button'),
                        ),
                        const SizedBox(width: Gaps.sm),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(64, 44),
                            ),
                            onPressed: () => setState(() {
                              _cookieBanner = false;
                              _cookieStatus = 'accepted';
                            }),
                            child: const Text('Accept'),
                          ).actionId('challenges_cookie_accept_button'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
