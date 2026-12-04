import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../session/reading_session.dart';

/// Turns the keep-the-screen-on lock on or off.
typedef ScreenWakeLock = Future<void> Function(bool enabled);

Future<void> _wakelockPlus(bool enabled) =>
    WakelockPlus.toggle(enable: enabled);

/// Keeps the screen on while the stopwatch runs, so the phone does not dim
/// or lock in the middle of a reading test. Once the stopwatch stops, the
/// device's normal screen timeout applies again.
class KeepScreenOn extends StatefulWidget {
  const KeepScreenOn({
    super.key,
    required this.session,
    required this.child,
    ScreenWakeLock? wakeLock,
  }) : wakeLock = wakeLock ?? _wakelockPlus;

  final ReadingSession session;
  final ScreenWakeLock wakeLock;
  final Widget child;

  @override
  State<KeepScreenOn> createState() => _KeepScreenOnState();
}

class _KeepScreenOnState extends State<KeepScreenOn> {
  bool _enabled = false;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_sync);
    _sync();
  }

  @override
  void didUpdateWidget(KeepScreenOn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session) {
      oldWidget.session.removeListener(_sync);
      widget.session.addListener(_sync);
      _sync();
    }
  }

  @override
  void dispose() {
    widget.session.removeListener(_sync);
    if (_enabled) _apply(false);
    super.dispose();
  }

  void _sync() {
    final running = widget.session.isRunning;
    if (running != _enabled) _apply(running);
  }

  void _apply(bool enabled) {
    _enabled = enabled;
    unawaited(_request(widget.wakeLock, enabled));
  }

  static Future<void> _request(ScreenWakeLock wakeLock, bool enabled) async {
    try {
      await wakeLock(enabled);
    } catch (error) {
      // Best effort: where the screen cannot be kept on (an unsupported
      // browser, for example) the app works as before.
      debugPrint('Screen wake lock unavailable: $error');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
