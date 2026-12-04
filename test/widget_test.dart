import 'package:dyslexia_reading_speed_app/app.dart';
import 'package:dyslexia_reading_speed_app/l10n/app_strings.dart';
import 'package:dyslexia_reading_speed_app/session/reading_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_clock.dart';

Future<ReadingSession> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  FakeViewPadding padding = FakeViewPadding.zero,
  AppLanguage language = AppLanguage.en,
  double textScale = 1,
  FakeClock? clock,
  List<bool>? wakeLockRequests,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  tester.view.padding = FakeViewPadding(
    left: padding.left * 3,
    top: padding.top * 3,
    right: padding.right * 3,
    bottom: padding.bottom * 3,
  );
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final session = ReadingSession(clock: (clock ?? FakeClock()).call);
  addTearDown(session.dispose);
  await tester.pumpWidget(
    ReadingSpeedApp(
      session: session,
      initialLanguage: language,
      wakeLock: (enabled) async => wakeLockRequests?.add(enabled),
    ),
  );
  return session;
}

Future<void> tapKeys(WidgetTester tester, String digits) async {
  for (final digit in digits.split('')) {
    await tester.tap(find.byKey(ValueKey('digit-$digit')));
    await tester.pump();
  }
}

/// Lets cross-fades, snack bars and other short animations finish. Works
/// while the stopwatch runs, when pumpAndSettle would never return.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('times a reading and calculates the words per minute', (
    tester,
  ) async {
    final clock = FakeClock();
    await pumpApp(tester, clock: clock);

    expect(find.text('00:00.0'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await settle(tester);
    expect(find.text('Timing'), findsOneWidget);

    clock.advance(const Duration(minutes: 1, seconds: 30));
    await settle(tester);
    expect(find.text('01:30.0'), findsOneWidget);

    await tester.tap(find.text('Stop'));
    await settle(tester);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);

    await tapKeys(tester, '150');
    expect(find.text('150'), findsOneWidget);

    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();
    expect(find.text('100 wpm'), findsOneWidget);
    expect(find.text('150 words in 01:30'), findsOneWidget);
  });

  testWidgets('delete and clear keys edit the word count', (tester) async {
    await pumpApp(tester);
    await tapKeys(tester, '1234');
    expect(find.text('1234'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('delete')));
    await tester.pump();
    expect(find.text('123'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('clear')));
    await tester.pump();
    expect(find.text('123'), findsNothing);
  });

  testWidgets('explains what is missing instead of calculating', (
    tester,
  ) async {
    final clock = FakeClock();
    await pumpApp(tester, clock: clock);

    await tester.tap(find.text('Calculate'));
    await settle(tester);
    expect(find.text('Time the reading before calculating.'), findsOneWidget);

    await tester.tap(find.text('Start'));
    clock.advance(const Duration(seconds: 20));
    await settle(tester);
    await tester.tap(find.text('Stop'));
    await settle(tester);
    await tester.tap(find.text('Calculate'));
    await settle(tester);
    expect(find.text('Enter the number of words read.'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('reset clears the session and can be undone', (tester) async {
    final clock = FakeClock();
    await pumpApp(tester, clock: clock);

    await tester.tap(find.text('Start'));
    clock.advance(const Duration(seconds: 60));
    await settle(tester);
    await tester.tap(find.text('Stop'));
    await settle(tester);
    await tapKeys(tester, '90');
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();
    expect(find.text('90 wpm'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await settle(tester);
    expect(find.text('00:00.0'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('01:00.0'), findsOneWidget);
    expect(find.text('90 wpm'), findsOneWidget);
  });

  testWidgets('keeps the screen on only while the stopwatch runs', (
    tester,
  ) async {
    final requests = <bool>[];
    final clock = FakeClock();
    await pumpApp(tester, clock: clock, wakeLockRequests: requests);
    expect(requests, isEmpty);

    await tester.tap(find.text('Start'));
    await settle(tester);
    expect(requests, [true]);

    clock.advance(const Duration(seconds: 5));
    await tester.tap(find.text('Stop'));
    await settle(tester);
    expect(requests, [true, false]);

    // Resetting a running stopwatch releases the lock; undoing takes it back.
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await tester.tap(find.text('Reset'));
    await settle(tester);
    expect(requests, [true, false, true, false]);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(requests, [true, false, true, false, true]);

    // Leaving the screen releases it too.
    await tester.pumpWidget(const SizedBox());
    expect(requests.last, isFalse);
  });

  for (final language in AppLanguage.values) {
    testWidgets('the help sheet explains whole seconds (${language.name})', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(320, 568), language: language);
      final s = AppStrings(language);
      await tester.tap(find.byTooltip(s.howItWorks));
      await tester.pumpAndSettle();
      expect(find.text(s.formula), findsOneWidget);
      expect(find.text(s.wholeSecondsNote), findsOneWidget);
    });
  }

  testWidgets('switches between Portuguese and English', (tester) async {
    await pumpApp(tester, language: AppLanguage.pt);
    expect(find.text('Iniciar'), findsOneWidget);
    expect(find.text('00:00,0'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('English'));
    await settle(tester);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('00:00.0'), findsOneWidget);
  });

  testWidgets('keyboard shortcuts drive the stopwatch and keypad', (
    tester,
  ) async {
    final clock = FakeClock();
    await pumpApp(tester, clock: clock, size: const Size(1280, 800));

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    clock.advance(const Duration(seconds: 30));
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit6, character: '6');
    await tester.sendKeyEvent(LogicalKeyboardKey.digit0, character: '0');
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1, character: '1');
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('120 wpm'), findsOneWidget);
  });

  // Every layout must fit without overflowing, in both languages, with
  // larger text, and with the longest labels and numbers on screen.
  const phonePortrait = FakeViewPadding(top: 47, bottom: 34);
  const phoneLandscape = FakeViewPadding(left: 47, right: 47, bottom: 21);
  final screens = <String, (Size, FakeViewPadding)>{
    'small phone 320×568': (
      const Size(320, 568),
      const FakeViewPadding(top: 20),
    ),
    'iPhone SE 375×667': (const Size(375, 667), const FakeViewPadding(top: 20)),
    'Android 360×800': (
      const Size(360, 800),
      const FakeViewPadding(top: 24, bottom: 24),
    ),
    'iPhone 390×844': (const Size(390, 844), phonePortrait),
    'large phone 430×932': (const Size(430, 932), phonePortrait),
    'small landscape 640×360': (
      const Size(640, 360),
      const FakeViewPadding(top: 24),
    ),
    'Android landscape 800×360': (
      const Size(800, 360),
      const FakeViewPadding(top: 24, right: 48),
    ),
    'iPhone landscape 844×390': (const Size(844, 390), phoneLandscape),
    'large landscape 932×430': (const Size(932, 430), phoneLandscape),
    'tablet portrait 820×1180': (
      const Size(820, 1180),
      const FakeViewPadding(top: 24, bottom: 20),
    ),
    'tablet landscape 1180×820': (
      const Size(1180, 820),
      const FakeViewPadding(top: 24, bottom: 20),
    ),
    'desktop 1440×900': (const Size(1440, 900), FakeViewPadding.zero),
    'square window 900×900': (const Size(900, 900), FakeViewPadding.zero),
  };

  for (final MapEntry(key: name, value: (size, padding)) in screens.entries) {
    for (final language in AppLanguage.values) {
      for (final textScale in [1.0, 1.2]) {
        testWidgets('fits on $name, ${language.name}, text ×$textScale', (
          tester,
        ) async {
          final clock = FakeClock();
          final session = await pumpApp(
            tester,
            size: size,
            padding: padding,
            language: language,
            textScale: textScale,
            clock: clock,
          );
          await settle(tester);

          // Paused (longest button label), six-digit count, outdated score.
          session.toggleTimer();
          clock.advance(const Duration(minutes: 59, seconds: 59));
          session.toggleTimer();
          for (var i = 0; i < 6; i++) {
            session.appendDigit(8);
          }
          session.calculate();
          session.deleteDigit();
          // Any overflow is reported by the framework and fails the test.
          await tester.pumpAndSettle();
        });
      }
    }
  }
}
