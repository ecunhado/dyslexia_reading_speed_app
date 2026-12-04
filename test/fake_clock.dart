/// Clock for tests: time only moves when [advance] is called.
class FakeClock {
  Duration _now = Duration.zero;

  Duration call() => _now;

  void advance(Duration duration) => _now += duration;
}
