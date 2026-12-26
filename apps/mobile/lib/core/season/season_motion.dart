import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'frame_watch.dart';
import 'season.dart';
import 'season_scope.dart';

/// The clock of a holiday scene. [builder] gets the seconds to draw at, or
/// null when the scene holds still (weak phone, reduced motion).
///
/// The clock stops by itself when the page is covered or in another tab, when
/// the app leaves the foreground, and once the page scrolls past [scrollLimit].
class SeasonMotion extends StatefulWidget {
  const SeasonMotion({
    required this.builder,
    this.scrollLimit,
    this.watchFrames = false,
    super.key,
  });

  final Widget Function(BuildContext context, ValueListenable<double>? seconds)
  builder;
  final double? scrollLimit;

  /// Report through [SeasonScope] when this phone cannot keep up. Off while
  /// the app is opening: frames are slow then for other reasons.
  final bool watchFrames;

  @override
  State<SeasonMotion> createState() => _SeasonMotionState();
}

class _SeasonMotionState extends State<SeasonMotion>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _seconds = ValueNotifier<double>(0);
  final _watch = FrameWatch();
  double _before = 0;
  bool _still = true;
  bool _watching = false;
  ScrollPosition? _scroll;

  void _tick(Duration elapsed) => _seconds.value =
      _before + elapsed.inMicroseconds / Duration.microsecondsPerSecond;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tier = SeasonScope.of(context)?.tier ?? DecorTier.still;
    _still = tier == DecorTier.still || MediaQuery.disableAnimationsOf(context);
    if (widget.scrollLimit != null) {
      final scroll = Scrollable.maybeOf(context)?.position;
      if (scroll != _scroll) {
        _scroll?.removeListener(_update);
        _scroll = scroll?..addListener(_update);
      }
    }
    _update();
  }

  void _update() {
    final scroll = _scroll;
    final away =
        scroll != null &&
        scroll.hasPixels &&
        scroll.pixels > (widget.scrollLimit ?? double.infinity);
    final run = !_still && !away;
    if (run == _ticker.isActive) return;
    if (run) {
      _ticker.start();
    } else {
      _before = _seconds.value;
      _ticker.stop();
    }
    _setWatching(run && widget.watchFrames);
  }

  void _setWatching(bool on) {
    // Debug frames are slow on any phone.
    if (on == _watching || kDebugMode) return;
    _watching = on;
    if (on) {
      _watch.reset();
      SchedulerBinding.instance.addTimingsCallback(_timings);
    } else {
      SchedulerBinding.instance.removeTimingsCallback(_timings);
    }
  }

  void _timings(List<FrameTiming> frames) {
    // Frames of another page or tab say nothing about this scene.
    if (!mounted || _ticker.muted) return;
    for (final frame in frames) {
      final build = frame.buildDuration, raster = frame.rasterDuration;
      if (_watch.add(build > raster ? build : raster)) {
        SeasonScope.reportSlow(context);
        return;
      }
    }
  }

  @override
  void dispose() {
    _scroll?.removeListener(_update);
    _setWatching(false);
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _still ? null : _seconds);
}
