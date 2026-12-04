/// Splits [elapsed] into a clock part (`mm:ss`, or `h:mm:ss` past an hour)
/// and the tenths of a second.
({String clock, String tenths}) splitElapsed(Duration elapsed) {
  final totalTenths = elapsed.inMilliseconds ~/ 100;
  final totalSeconds = totalTenths ~/ 10;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds ~/ 60) % 60;
  final seconds = totalSeconds % 60;
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  final clock = hours > 0
      ? '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}'
      : '${twoDigits(minutes)}:${twoDigits(seconds)}';
  return (clock: clock, tenths: '${totalTenths % 10}');
}

/// Formats [elapsed] as `mm:ss` plus tenths, e.g. `01:02,4` or `01:02.4`.
String formatElapsed(Duration elapsed, String decimalSeparator) {
  final parts = splitElapsed(elapsed);
  return '${parts.clock}$decimalSeparator${parts.tenths}';
}
