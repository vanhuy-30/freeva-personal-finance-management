/// Decides from real frames whether a phone keeps up with a moving scene.
///
/// Frames are judged in windows of [window]. Two slow windows in a row (about
/// three seconds) count, so one heavy moment such as a page loading does not.
class FrameWatch {
  static const window = 90;

  /// 1.5 frames at 60 Hz.
  static const slowFrame = Duration(milliseconds: 25);
  static const slowShare = .15;

  int _frames = 0;
  int _slow = 0;
  int _slowWindows = 0;

  /// [work] is the longer of building and drawing the frame. True once the
  /// scene should do less; counting then starts again.
  bool add(Duration work) {
    _frames++;
    if (work >= slowFrame) _slow++;
    if (_frames < window) return false;
    _slowWindows = _slow >= window * slowShare ? _slowWindows + 1 : 0;
    _frames = 0;
    _slow = 0;
    if (_slowWindows < 2) return false;
    _slowWindows = 0;
    return true;
  }

  void reset() {
    _frames = 0;
    _slow = 0;
    _slowWindows = 0;
  }
}
