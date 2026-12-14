/// Counts taps for the hidden login of the demo Gemeinde: [tapsNeeded] taps
/// within [window] open the login. Like the Android developer options there
/// is no hint and no counter.
class HiddenLoginTrigger {
  HiddenLoginTrigger({
    this.tapsNeeded = 7,
    this.window = const Duration(seconds: 3),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final int tapsNeeded;
  final Duration window;
  final DateTime Function() _now;
  final List<DateTime> _taps = [];

  /// Records a tap. True when it completes the sequence; counting then starts
  /// over.
  bool registerTap() {
    final now = _now();
    _taps
      ..add(now)
      ..removeWhere((tap) => now.difference(tap) > window);
    if (_taps.length < tapsNeeded) return false;
    _taps.clear();
    return true;
  }
}
