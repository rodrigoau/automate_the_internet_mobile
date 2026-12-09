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
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.white, 0.25)!],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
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
          child: const _GestureTarget(label: 'Tap me', color: AppColors.indigo),
        ).actionId('gestures_tap_target'),
        const SizedBox(height: Gaps.md),
        GestureDetector(
          onDoubleTap: () => setState(() => _doubleTaps++),
          child: const _GestureTarget(
            label: 'Double tap me',
            color: AppColors.tealAccent,
          ),
        ).actionId('gestures_double_tap_target'),
        const SizedBox(height: Gaps.md),
        GestureDetector(
          onLongPress: () => setState(() => _longPresses++),
          child: const _GestureTarget(
            label: 'Long press me (500 ms)',
            color: AppColors.coralAccent,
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

class _SwipeCard {
  const _SwipeCard(this.name, this.colors);

  final String name;
  final List<Color> colors;
}

const _swipeCards = [
  _SwipeCard('Indigo', [AppColors.indigo, AppColors.violet]),
  _SwipeCard('Teal', [AppColors.tealAccent, Color(0xFF2DD4BF)]),
  _SwipeCard('Coral', [AppColors.coralAccent, Color(0xFFFB923C)]),
  _SwipeCard('Purple', [AppColors.violet, AppColors.fuchsia]),
  _SwipeCard('Ocean', [AppColors.blue, AppColors.sky]),
  _SwipeCard('Forest', [AppColors.emerald, Color(0xFF34D399)]),
];

const _swipeIcons = {
  'left': Icons.arrow_back_rounded,
  'right': Icons.arrow_forward_rounded,
  'up': Icons.arrow_upward_rounded,
  'down': Icons.arrow_downward_rounded,
};

_SwipeCard _swipeCardAt(int index) => _swipeCards[index % _swipeCards.length];

String _directionOf(Offset vector) => vector.dx.abs() > vector.dy.abs()
    ? (vector.dx > 0 ? 'right' : 'left')
    : (vector.dy > 0 ? 'down' : 'up');

Offset _unitOf(String direction) => switch (direction) {
  'left' => const Offset(-1, 0),
  'right' => const Offset(1, 0),
  'up' => const Offset(0, -1),
  _ => const Offset(0, 1),
};

/// A card that was just swiped away and is flying off-screen.
class _OutgoingCard {
  const _OutgoingCard(this.index, this.direction, this.from, this.to);

  final int index;
  final String direction;
  final Offset from;
  final Offset to;
}

/// Card deck: the top card follows the finger, tilts, shows a direction
/// stamp and flies away on release while the next card rises into place.
/// Readouts update immediately on release; animations are purely visual,
/// so assertions never depend on animation timing.
class _SwipeTabState extends State<_SwipeTab> with TickerProviderStateMixin {
  static const _deckDepth = 3;
  static const _deckStep = 14.0;

  String _direction = 'none';
  int _count = 0;
  Offset _drag = Offset.zero;
  Offset _snapFrom = Offset.zero;
  _OutgoingCard? _outgoing;

  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final AnimationController _snap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  @override
  void initState() {
    super.initState();
    _fly
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() => _outgoing = null);
        }
      });
    _snap.addListener(() {
      final t = Curves.easeOutBack.transform(_snap.value);
      setState(() => _drag = Offset.lerp(_snapFrom, Offset.zero, t)!);
    });
  }

  @override
  void dispose() {
    _fly.dispose();
    _snap.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails _) => _snap.stop();

  void _onPanUpdate(DragUpdateDetails details) =>
      setState(() => _drag += details.delta);

  void _onPanEnd(DragEndDetails details, Size size) {
    final velocity = details.velocity.pixelsPerSecond;
    // A fast flick or a long enough drag counts as a swipe; otherwise the
    // card springs back to the center.
    final bool isSwipe =
        velocity.distance >= 100 || _drag.distance > size.shortestSide / 4;
    if (!isSwipe) {
      _snapFrom = _drag;
      _snap.forward(from: 0);
      return;
    }
    final direction = _directionOf(velocity.distance >= 100 ? velocity : _drag);

    final unit = _unitOf(direction);
    setState(() {
      _outgoing = _OutgoingCard(
        _count,
        direction,
        _drag,
        Offset(unit.dx * size.width * 1.4, unit.dy * size.height * 1.4),
      );
      _drag = Offset.zero;
      _count++;
      _direction = direction;
    });
    _fly.forward(from: 0);
  }

  Widget _deckCard(int depth, Size size) {
    // While a card flies away, every card behind it rises one slot.
    final rise = _outgoing == null
        ? 1.0
        : Curves.easeOutCubic.transform(_fly.value);
    final slot = depth + (1 - rise);
    final isTop = depth == 0;
    final index = _count + depth;

    Widget card = _SwipeCardView(
      card: _swipeCardAt(index),
      number: index + 1,
      lastDirection: isTop ? _direction : null,
      stamp: isTop && _drag.distance > 12 ? _directionOf(_drag) : null,
      stampOpacity: (_drag.distance / 120).clamp(0.0, 1.0),
    );

    card = Transform.translate(
      offset: Offset(0, slot * _deckStep),
      child: Transform.scale(
        scale: 1 - slot * 0.06,
        alignment: Alignment.bottomCenter,
        child: card,
      ),
    );

    if (isTop) {
      card = Transform.translate(
        offset: _drag,
        child: Transform.rotate(
          angle: _drag.dx / size.width * 0.35,
          child: card,
        ),
      );
    }

    return Opacity(opacity: (_deckDepth - slot).clamp(0.0, 1.0), child: card);
  }

  Widget _outgoingCard(_OutgoingCard out, Size size) {
    final t = Curves.easeInCubic.transform(_fly.value);
    final offset = Offset.lerp(out.from, out.to, t)!;
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: offset.dx / size.width * 0.35,
        child: Opacity(
          opacity: 1 - _fly.value * 0.4,
          child: _SwipeCardView(
            card: _swipeCardAt(out.index),
            number: out.index + 1,
            stamp: out.direction,
            stampOpacity: 1,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _swipeCardAt(_count);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StatusMessage(
          id: 'gestures_swipe_instructions',
          message: 'Swipe the card in any direction to reveal the next one.',
        ),
        const SizedBox(height: Gaps.md),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: _onPanStart,
                onPanUpdate: _onPanUpdate,
                onPanEnd: (details) => _onPanEnd(details, size),
                child: Padding(
                  padding: const EdgeInsets.only(
                    bottom: _deckStep * (_deckDepth - 1),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    fit: StackFit.expand,
                    children: [
                      for (var depth = _deckDepth - 1; depth >= 0; depth--)
                        _deckCard(depth, size),
                      if (_outgoing case final out?) _outgoingCard(out, size),
                    ],
                  ),
                ),
              ).testId('gestures_swipe_area');
            },
          ),
        ),
        const SizedBox(height: Gaps.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _swipeCards.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _count % _swipeCards.length ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _swipeCards[i].colors.first.withValues(
                    alpha: i == _count % _swipeCards.length ? 1 : 0.35,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
        ValueReadout(
          id: 'gestures_swipe_card',
          label: 'Card',
          value: '#${_count + 1} ${current.name}',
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

class _SwipeCardView extends StatelessWidget {
  const _SwipeCardView({
    required this.card,
    required this.number,
    this.lastDirection,
    this.stamp,
    this.stampOpacity = 0,
  });

  final _SwipeCard card;
  final int number;

  /// Only the top card shows the last detected direction.
  final String? lastDirection;

  /// Direction badge shown while dragging / flying away.
  final String? stamp;
  final double stampOpacity;

  @override
  Widget build(BuildContext context) {
    const white = Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: card.colors,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: card.colors.first.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Card #$number',
                style: const TextStyle(
                  color: white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _swipeIcons[lastDirection] ?? Icons.swipe_rounded,
                  color: white,
                  size: 64,
                ),
                const SizedBox(height: Gaps.sm),
                Text(
                  card.name,
                  style: const TextStyle(
                    color: white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (lastDirection != null) ...[
                  const SizedBox(height: Gaps.xs),
                  Text(
                    'Swipe area\nLast: $lastDirection',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: white.withValues(alpha: 0.85),
                      fontSize: 15,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (stamp != null)
            Positioned(
              top: 56,
              left: 0,
              right: 0,
              child: Opacity(
                opacity: stampOpacity,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: white, width: 3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_swipeIcons[stamp], color: white, size: 22),
                        const SizedBox(width: Gaps.xs),
                        Text(
                          stamp!.toUpperCase(),
                          style: const TextStyle(
                            color: white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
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
    ('Welcome', AppColors.indigo),
    ('Discover', AppColors.tealAccent),
    ('Practice', AppColors.coralAccent),
    ('Automate', AppColors.violet),
    ('Ship it', AppColors.emerald),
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
                color: Theme.of(context).colorScheme.primaryContainer,
                alignment: Alignment.center,
                child: Icon(
                  Icons.map_outlined,
                  size: 160,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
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
          color: _unlocked ? context.palette.success : scheme.onSurfaceVariant,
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
                            ? context.palette.success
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
