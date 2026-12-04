import 'package:dyslexia_reading_speed_app/session/reading_session.dart';
import 'package:dyslexia_reading_speed_app/session/time_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_clock.dart';

void main() {
  late FakeClock clock;
  late ReadingSession session;

  setUp(() {
    clock = FakeClock();
    session = ReadingSession(clock: clock.call);
  });

  group('stopwatch', () {
    test('starts idle at zero', () {
      expect(session.status, TimerStatus.idle);
      expect(session.elapsed, Duration.zero);
    });

    test('counts while running and keeps the time when stopped', () {
      session.toggleTimer();
      expect(session.status, TimerStatus.running);
      clock.advance(const Duration(seconds: 12));
      expect(session.elapsed, const Duration(seconds: 12));

      session.toggleTimer();
      expect(session.status, TimerStatus.paused);
      clock.advance(const Duration(seconds: 30));
      expect(session.elapsed, const Duration(seconds: 12));
    });

    test('continues from where it stopped', () {
      session.toggleTimer();
      clock.advance(const Duration(seconds: 10));
      session.toggleTimer();
      clock.advance(const Duration(minutes: 5));
      session.toggleTimer();
      clock.advance(const Duration(seconds: 5));
      expect(session.elapsed, const Duration(seconds: 15));
    });
  });

  group('words', () {
    test('digits build up the number', () {
      for (final digit in [1, 2, 0, 7]) {
        session.appendDigit(digit);
      }
      expect(session.words, 1207);
    });

    test('a leading zero is ignored', () {
      session.appendDigit(0);
      session.appendDigit(5);
      expect(session.words, 5);
    });

    test('stops at ${ReadingSession.maxDigits} digits', () {
      for (var i = 0; i < 9; i++) {
        session.appendDigit(9);
      }
      expect(session.words, 999999);
    });

    test('delete removes the last digit and clear removes all', () {
      for (final digit in [4, 5, 6]) {
        session.appendDigit(digit);
      }
      session.deleteDigit();
      expect(session.words, 45);
      session.clearWords();
      expect(session.words, 0);
    });

    test('rejects values that are not digits', () {
      expect(() => session.appendDigit(10), throwsRangeError);
    });
  });

  group('calculate', () {
    test('words per minute from the timed reading', () {
      session.toggleTimer();
      clock.advance(const Duration(minutes: 1, seconds: 30));
      session.toggleTimer();
      for (final digit in [1, 5, 0]) {
        session.appendDigit(digit);
      }

      expect(session.calculate(), CalculationOutcome.calculated);
      expect(session.result!.wordsPerMinute, 100);
      expect(session.result!.words, 150);
      expect(session.result!.elapsed, const Duration(seconds: 90));
    });

    test('counts whole seconds, dropping the tenths', () {
      for (final shown in [16000, 16090, 16999]) {
        final clock = FakeClock();
        final session = ReadingSession(clock: clock.call)..toggleTimer();
        clock.advance(Duration(milliseconds: shown)); // 00:16.0 to 00:16.9
        session.toggleTimer();
        for (final digit in [2, 1]) {
          session.appendDigit(digit);
        }
        session.calculate();
        expect(session.result!.elapsed, const Duration(seconds: 16));
        expect(session.result!.wordsPerMinute, 78.75);
        expect(session.result!.roundedWordsPerMinute, 79);
        expect(session.isResultOutdated, isFalse);
      }
    });

    test('a time under one whole second cannot be calculated', () {
      session.toggleTimer();
      clock.advance(const Duration(milliseconds: 900));
      session.toggleTimer();
      session.appendDigit(5);
      expect(session.calculate(), CalculationOutcome.missingTime);
    });

    test('timing on within the same second keeps the score current', () {
      session.toggleTimer();
      clock.advance(const Duration(milliseconds: 20100));
      session.toggleTimer();
      session.appendDigit(4);
      session.calculate();
      session.toggleTimer();
      clock.advance(const Duration(milliseconds: 500)); // 00:20.6
      session.toggleTimer();
      expect(session.isResultOutdated, isFalse);
      session.toggleTimer();
      clock.advance(const Duration(milliseconds: 500)); // 00:21.1
      session.toggleTimer();
      expect(session.isResultOutdated, isTrue);
    });

    test('rounds halves up', () {
      session.toggleTimer();
      clock.advance(const Duration(seconds: 8));
      session.toggleTimer();
      session.appendDigit(1);
      session.calculate();
      expect(session.result!.wordsPerMinute, 7.5);
      expect(session.result!.roundedWordsPerMinute, 8);
    });

    test('needs a timed reading', () {
      session.appendDigit(5);
      expect(session.calculate(), CalculationOutcome.missingTime);
      expect(session.result, isNull);
    });

    test('needs a word count', () {
      session.toggleTimer();
      clock.advance(const Duration(seconds: 30));
      expect(session.calculate(), CalculationOutcome.missingWords);
      expect(session.result, isNull);
    });

    test('flags the score once the words or the stopped time change', () {
      session.toggleTimer();
      clock.advance(const Duration(seconds: 60));
      session.toggleTimer();
      session.appendDigit(8);
      session.calculate();
      expect(session.isResultOutdated, isFalse);

      session.appendDigit(0);
      expect(session.isResultOutdated, isTrue);
      session.deleteDigit();
      expect(session.isResultOutdated, isFalse);

      session.toggleTimer();
      clock.advance(const Duration(seconds: 2));
      session.toggleTimer();
      expect(session.isResultOutdated, isTrue);
    });
  });

  group('reset', () {
    test('clears everything and can be undone', () {
      session.toggleTimer();
      clock.advance(const Duration(seconds: 40));
      session.toggleTimer();
      session.appendDigit(7);
      session.calculate();
      final result = session.result;

      final snapshot = session.reset();
      expect(session.hasData, isFalse);
      expect(session.status, TimerStatus.idle);
      expect(session.words, 0);
      expect(session.result, isNull);

      session.restore(snapshot);
      expect(session.elapsed, const Duration(seconds: 40));
      expect(session.words, 7);
      expect(session.result, same(result));
    });

    test('undo keeps a running stopwatch counting', () {
      session.toggleTimer();
      clock.advance(const Duration(seconds: 5));
      final snapshot = session.reset();
      clock.advance(const Duration(seconds: 3));
      session.restore(snapshot);
      expect(session.isRunning, isTrue);
      expect(session.elapsed, const Duration(seconds: 8));
    });
  });

  group('time format', () {
    test('minutes, seconds and tenths', () {
      expect(
        formatElapsed(const Duration(milliseconds: 62480), ','),
        '01:02,4',
      );
      expect(formatElapsed(Duration.zero, '.'), '00:00.0');
    });

    test('hours when needed', () {
      expect(
        formatElapsed(const Duration(hours: 1, minutes: 2, seconds: 3), '.'),
        '1:02:03.0',
      );
    });
  });
}
