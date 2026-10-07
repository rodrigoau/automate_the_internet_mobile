import 'package:flutter/material.dart';

import '../../core/automation/test_id.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Touch gestures that need W3C Actions / `mobile:` gesture commands.
/// Each tab is non-scrollable so gestures never compete with a scroll view.
class GesturesScreen extends StatelessWidget {
  const GesturesScreen({super.key});

  static const _tabs = [
    ('taps', 'Taps', Icons.touch_app_outlined, _TapsTab()),
    ('swipe', 'Swipe', Icons.swipe, _SwipeTab()),
    ('drag', 'Drag & drop', Icons.open_with, _DragDropTab()),
    ('carousel', 'Carousel', Icons.view_carousel_outlined, _CarouselTab()),
    ('zoom', 'Zoom', Icons.zoom_in, _ZoomTab()),
    ('unlock', 'Slide', Icons.lock_open, _SlideToUnlockTab()),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gestures'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final (id, label, icon, _) in _tabs)
                Tab(
                  icon: Icon(icon),
                  child: Text(label).testId('gestures_tab_$id'),
                ),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (_, _, _, page) in _tabs)
              Padding(padding: Gaps.pagePadding, child: page),
          ],
        ),
      ),
    );
  }
}

class _GestureTarget extends StatelessWidget {
  const _GestureTarget({
    required this.label,
    required this.color,
    this.height = 96,
  });

  final String label;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
    );
  }
}

// ------------------------------------------------------------------- taps

class _TapsTab extends StatefulWidget {
  const _TapsTab();

  @override
  State<_TapsTab> createState() => _TapsTabState();
}

class _TapsTabState extends State<_TapsTab> {
  int _taps = 0;
  int _doubleTaps = 0;
  int _longPresses = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => setState(() => _taps++),
          child: const _GestureTarget(label: 'Tap me', color: Colors.indigo),
        ).actionId('gestures_tap_target'),
        const SizedBox(height: Gaps.md),
        GestureDetector(
          onDoubleTap: () => setState(() => _doubleTaps++),
          child: const _GestureTarget(
            label: 'Double tap me',
            color: Colors.teal,
          ),
        ).actionId('gestures_double_tap_target'),
        const SizedBox(height: Gaps.md),
        GestureDetector(
          onLongPress: () => setState(() => _longPresses++),
          child: const _GestureTarget(
            label: 'Long press me (500 ms)',
            color: Colors.deepOrange,
          ),
        ).actionId('gestures_long_press_target'),
        const SizedBox(height: Gaps.md),
        ValueReadout(id: 'gestures_tap_count', label: 'Taps', value: '$_taps'),
        ValueReadout(
          id: 'gestures_double_tap_count',
          label: 'Double taps',
          value: '$_doubleTaps',
        ),
        ValueReadout(
          id: 'gestures_long_press_count',
          label: 'Long presses',
          value: '$_longPresses',
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ swipe

class _SwipeTab extends StatefulWidget {
  const _SwipeTab();

  @override
  State<_SwipeTab> createState() => _SwipeTabState();
}

class _SwipeTabState extends State<_SwipeTab> {
  String _direction = 'none';
  int _count = 0;

  void _onPanEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;
    if (velocity.distance < 100) return;
    final horizontal = velocity.dx.abs() > velocity.dy.abs();
    setState(() {
      _count++;
      _direction = horizontal
          ? (velocity.dx > 0 ? 'right' : 'left')
          : (velocity.dy > 0 ? 'down' : 'up');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StatusMessage(
          id: 'gestures_swipe_instructions',
          message: 'Swipe inside the box in any direction.',
        ),
        const SizedBox(height: Gaps.md),
        Expanded(
          child: GestureDetector(
            onPanEnd: _onPanEnd,
            child: _GestureTarget(
              label: 'Swipe area\nLast: $_direction',
              color: Colors.blueGrey,
              height: double.infinity,
            ),
          ).testId('gestures_swipe_area'),
        ),
        ValueReadout(
          id: 'gestures_swipe_direction',
          label: 'Direction',
          value: _direction,
        ),
        ValueReadout(
          id: 'gestures_swipe_count',
          label: 'Swipes',
          value: '$_count',
        ),
      ],
    );
  }
}

// -------------------------------------------------------------- drag drop

class _DragDropTab extends StatefulWidget {
  const _DragDropTab();

  @override
  State<_DragDropTab> createState() => _DragDropTabState();
}

class _DragDropTabState extends State<_DragDropTab> {
  static const _fruits = ['Apple', 'Banana', 'Cherry'];
  final List<String> _basket = [];

  @override
  Widget build(BuildContext context) {
    final remaining = _fruits.where((f) => !_basket.contains(f)).toList();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StatusMessage(
          id: 'gestures_drag_instructions',
          message: 'Long-press a fruit and drop it into the basket.',
        ),
        const SizedBox(height: Gaps.md),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: Gaps.sm,
          runSpacing: Gaps.sm,
          children: [
            for (final fruit in remaining)
              LongPressDraggable<String>(
                data: fruit,
                delay: const Duration(milliseconds: 300),
                feedback: Material(
                  color: Colors.transparent,
                  child: Chip(label: Text(fruit)),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: Chip(label: Text(fruit)),
                ),
                child: Chip(
                  avatar: const Icon(Icons.drag_indicator, size: 18),
                  label: Text(fruit),
                ),
              ).testId('gestures_draggable_${fruit.toLowerCase()}'),
          ],
        ),
        const SizedBox(height: Gaps.lg),
        Expanded(
          child: DragTarget<String>(
            onAcceptWithDetails: (details) =>
                setState(() => _basket.add(details.data)),
            builder: (context, candidates, _) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: candidates.isEmpty
                    ? scheme.surfaceContainerHigh
                    : scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.primary, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shopping_basket_outlined, size: 48),
                  Text(candidates.isEmpty ? 'Drop here' : 'Release!'),
                ],
              ),
            ),
          ).testId('gestures_drop_zone'),
        ),
        ValueReadout(
          id: 'gestures_basket_value',
          label: 'Basket',
          value: _basket.isEmpty ? 'empty' : _basket.join(', '),
        ),
        TextButton(
          onPressed: () => setState(_basket.clear),
          child: const Text('Reset'),
        ).actionId('gestures_drag_reset_button'),
      ],
    );
  }
}

// --------------------------------------------------------------- carousel

class _CarouselTab extends StatefulWidget {
  const _CarouselTab();

  @override
  State<_CarouselTab> createState() => _CarouselTabState();
}

class _CarouselTabState extends State<_CarouselTab> {
  static const _slides = [
    ('Welcome', Colors.indigo),
    ('Discover', Colors.teal),
    ('Practice', Colors.deepOrange),
    ('Automate', Colors.purple),
    ('Ship it', Colors.green),
  ];

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) {
              final (title, color) = _slides[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gaps.xs),
                child: _GestureTarget(
                  label: title,
                  color: color,
                  height: double.infinity,
                ).testId('gestures_slide_${index + 1}'),
              );
            },
          ).testId('gestures_carousel'),
        ),
        const SizedBox(height: Gaps.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _slides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                width: i == _page ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _page
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Previous',
              onPressed: _page > 0 ? () => _goTo(_page - 1) : null,
              icon: const Icon(Icons.chevron_left),
            ).actionId('gestures_carousel_prev'),
            Expanded(
              child: Text(
                'Slide ${_page + 1} of ${_slides.length}',
                textAlign: TextAlign.center,
              ).testId('gestures_carousel_indicator'),
            ),
            IconButton(
              tooltip: 'Next',
              onPressed: _page < _slides.length - 1
                  ? () => _goTo(_page + 1)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ).actionId('gestures_carousel_next'),
          ],
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------- zoom

class _ZoomTab extends StatefulWidget {
  const _ZoomTab();

  @override
  State<_ZoomTab> createState() => _ZoomTabState();
}

class _ZoomTabState extends State<_ZoomTab> {
  final _controller = TransformationController();
  double _scale = 1;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final scale = _controller.value.getMaxScaleOnAxis();
      if ((scale - _scale).abs() > 0.01) setState(() => _scale = scale);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StatusMessage(
          id: 'gestures_zoom_instructions',
          message: 'Pinch with two fingers to zoom (multi-touch actions).',
        ),
        const SizedBox(height: Gaps.md),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: InteractiveViewer(
              transformationController: _controller,
              minScale: 1,
              maxScale: 5,
              child: Container(
                color: Colors.blueGrey.shade100,
                alignment: Alignment.center,
                child: const Icon(Icons.map_outlined, size: 160),
              ),
            ),
          ).testId('gestures_zoom_area'),
        ),
        Row(
          children: [
            Expanded(
              child: ValueReadout(
                id: 'gestures_zoom_value',
                label: 'Zoom',
                value: '${_scale.toStringAsFixed(1)}x',
              ),
            ),
            TextButton(
              onPressed: () => _controller.value = Matrix4.identity(),
              child: const Text('Reset'),
            ).actionId('gestures_zoom_reset_button'),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------- slide unlock

class _SlideToUnlockTab extends StatefulWidget {
  const _SlideToUnlockTab();

  @override
  State<_SlideToUnlockTab> createState() => _SlideToUnlockTabState();
}

class _SlideToUnlockTabState extends State<_SlideToUnlockTab> {
  static const _thumbSize = 56.0;
  double _offset = 0;
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          _unlocked ? Icons.lock_open : Icons.lock,
          size: 80,
          color: _unlocked ? Colors.green : scheme.onSurfaceVariant,
        ),
        const SizedBox(height: Gaps.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final maxOffset = constraints.maxWidth - _thumbSize;
            return Container(
              height: _thumbSize,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(_thumbSize / 2),
              ),
              child: Stack(
                children: [
                  const Center(child: Text('Slide to unlock  >>>')),
                  Positioned(
                    left: _offset,
                    child: GestureDetector(
                      onHorizontalDragUpdate: _unlocked
                          ? null
                          : (details) => setState(() {
                              _offset = (_offset + details.delta.dx).clamp(
                                0,
                                maxOffset,
                              );
                            }),
                      onHorizontalDragEnd: _unlocked
                          ? null
                          : (_) => setState(() {
                              // Must reach (almost) the end, else snap back.
                              if (_offset >= maxOffset * 0.95) {
                                _offset = maxOffset;
                                _unlocked = true;
                              } else {
                                _offset = 0;
                              }
                            }),
                      child: CircleAvatar(
                        radius: _thumbSize / 2,
                        backgroundColor: _unlocked
                            ? Colors.green
                            : scheme.primary,
                        child: Icon(
                          Icons.chevron_right,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ).testId('gestures_unlock_thumb'),
                  ),
                ],
              ),
            ).testId('gestures_unlock_track');
          },
        ),
        const SizedBox(height: Gaps.md),
        ValueReadout(
          id: 'gestures_unlock_status',
          label: 'Status',
          value: _unlocked ? 'unlocked' : 'locked',
        ),
        TextButton(
          onPressed: () => setState(() {
            _offset = 0;
            _unlocked = false;
          }),
          child: const Text('Lock again'),
        ).actionId('gestures_unlock_reset_button'),
      ],
    );
  }
}
