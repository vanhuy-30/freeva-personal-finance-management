import 'dart:async';

/// Runs one task again after a growing wait: 10, 20, 40, then every 60
/// seconds, until [reset].
class RetryTimer {
  static const _waits = [10, 20, 40, 60];

  Timer? _timer;
  int _tries = 0;

  /// Plans [run]; a run already planned stays as it is.
  void schedule(void Function() run) {
    if (_timer != null) return;
    final wait = _waits[_tries.clamp(0, _waits.length - 1)];
    _tries++;
    _timer = Timer(Duration(seconds: wait), () {
      _timer = null;
      run();
    });
  }

  /// Drops the planned run and starts over from the shortest wait.
  void reset() {
    _timer?.cancel();
    _timer = null;
    _tries = 0;
  }
}
