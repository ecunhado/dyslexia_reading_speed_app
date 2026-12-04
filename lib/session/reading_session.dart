import 'package:flutter/foundation.dart';

/// Returns a monotonically increasing time reading.
typedef Clock = Duration Function();

enum TimerStatus { idle, running, paused }

enum CalculationOutcome { calculated, missingTime, missingWords }

/// A words-per-minute score and the values it was calculated from.
@immutable
class ReadingResult {
  const ReadingResult({required this.words, required this.elapsed});

  final int words;

  /// The reading time in whole seconds: the stopwatch's tenths are dropped,
  /// so anything from 00:16.0 to 00:16.9 counts as 16 seconds.
  final Duration elapsed;

  int get _seconds => elapsed.inSeconds;

  /// words ÷ minutes.
  double get wordsPerMinute => words * 60 / _seconds;

  /// [wordsPerMinute] rounded to the nearest whole number, halves up.
  /// Computed with integers, so x.5 always rounds up.
  int get roundedWordsPerMinute => (words * 120 + _seconds) ~/ (2 * _seconds);
}

/// Everything [ReadingSession.reset] cleared, so it can be put back.
@immutable
class SessionSnapshot {
  const SessionSnapshot._(
    this._banked,
    this._runStart,
    this._words,
    this._result,
  );

  final Duration _banked;
  final Duration? _runStart;
  final int _words;
  final ReadingResult? _result;
}

/// State of one reading test: the stopwatch, the words read and the score.
class ReadingSession extends ChangeNotifier {
  ReadingSession({Clock? clock}) : _clock = clock ?? _monotonicClock();

  /// Longest word count that can be typed (999 999).
  static const maxDigits = 6;

  /// Shortest reading time a score is calculated for.
  static const minimumTime = Duration(seconds: 1);

  static Clock _monotonicClock() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }

  final Clock _clock;
  Duration _banked = Duration.zero; // time from runs that were stopped
  Duration? _runStart; // clock reading when the current run started
  int _words = 0;
  ReadingResult? _result;

  Duration get elapsed {
    final runStart = _runStart;
    return runStart == null ? _banked : _banked + (_clock() - runStart);
  }

  /// [elapsed] in whole seconds, the stopwatch's tenths dropped: the time
  /// scores are calculated from.
  Duration get countedElapsed => Duration(seconds: elapsed.inSeconds);

  bool get isRunning => _runStart != null;

  TimerStatus get status {
    if (isRunning) return TimerStatus.running;
    return _banked > Duration.zero ? TimerStatus.paused : TimerStatus.idle;
  }

  int get words => _words;

  ReadingResult? get result => _result;

  /// Whether there is anything for [reset] to clear.
  bool get hasData =>
      isRunning || _banked > Duration.zero || _words != 0 || _result != null;

  /// Whether the score no longer matches the words or the stopped time.
  bool get isResultOutdated {
    final result = _result;
    if (result == null) return false;
    return result.words != _words ||
        (!isRunning && result.elapsed != countedElapsed);
  }

  /// Starts the stopwatch, or stops it keeping the time so far.
  void toggleTimer() {
    if (isRunning) {
      _banked = elapsed;
      _runStart = null;
    } else {
      _runStart = _clock();
    }
    notifyListeners();
  }

  void appendDigit(int digit) {
    RangeError.checkValueInInterval(digit, 0, 9, 'digit');
    if (_words.toString().length >= maxDigits) return;
    final next = _words * 10 + digit;
    if (next == _words) return; // a leading zero changes nothing
    _words = next;
    notifyListeners();
  }

  void deleteDigit() {
    if (_words == 0) return;
    _words ~/= 10;
    notifyListeners();
  }

  void clearWords() {
    if (_words == 0) return;
    _words = 0;
    notifyListeners();
  }

  /// Calculates the words per minute from the words and the whole seconds
  /// on the stopwatch.
  CalculationOutcome calculate() {
    final time = countedElapsed;
    if (time < minimumTime) return CalculationOutcome.missingTime;
    if (_words == 0) return CalculationOutcome.missingWords;
    _result = ReadingResult(words: _words, elapsed: time);
    notifyListeners();
    return CalculationOutcome.calculated;
  }

  /// Clears the time, the words and the score. Returns what was cleared, for
  /// [restore].
  SessionSnapshot reset() {
    final snapshot = SessionSnapshot._(_banked, _runStart, _words, _result);
    _banked = Duration.zero;
    _runStart = null;
    _words = 0;
    _result = null;
    notifyListeners();
    return snapshot;
  }

  /// Undoes a [reset]. A stopwatch that was running keeps counting as if it
  /// had never been reset.
  void restore(SessionSnapshot snapshot) {
    _banked = snapshot._banked;
    _runStart = snapshot._runStart;
    _words = snapshot._words;
    _result = snapshot._result;
    notifyListeners();
  }
}
