import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../session/reading_session.dart';
import '../theme/brand.dart';
import 'fill_column.dart';
import 'keep_screen_on.dart';
import 'ui_scale.dart';
import 'widgets/about_sheet.dart';
import 'widgets/brand_header.dart';
import 'widgets/result_card.dart';
import 'widgets/timer_card.dart';
import 'widgets/words_card.dart';

/// The single screen: stopwatch, words keypad and score. Portrait stacks
/// them; landscape puts them side by side. Both fit without scrolling on
/// phones, and scroll only on very small windows.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.session, this.wakeLock});

  final ReadingSession session;

  /// Keeps the screen on while timing; the device's own lock if omitted.
  final ScreenWakeLock? wakeLock;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ReadingSession get _session => widget.session;
  bool _imagesRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode the brand images early so they never pop in, e.g. when the
    // sun replaces the magnifying-glass character on the first score.
    if (_imagesRequested) return;
    _imagesRequested = true;
    for (final asset in const [
      BrandAssets.logo,
      BrandAssets.sun,
      BrandAssets.magnifier,
    ]) {
      precacheImage(AssetImage(asset), context);
    }
  }

  void _toggleTimer() {
    HapticFeedback.mediumImpact();
    _session.toggleTimer();
  }

  void _appendDigit(int digit) {
    HapticFeedback.selectionClick();
    _session.appendDigit(digit);
  }

  void _deleteDigit() {
    HapticFeedback.selectionClick();
    _session.deleteDigit();
  }

  void _clearWords() {
    HapticFeedback.selectionClick();
    _session.clearWords();
  }

  void _calculate() {
    final s = AppStrings.of(context);
    switch (_session.calculate()) {
      case CalculationOutcome.calculated:
        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      case CalculationOutcome.missingTime:
        _showMessage(s.needTime);
      case CalculationOutcome.missingWords:
        _showMessage(s.needWords);
    }
  }

  void _reset() {
    if (!_session.hasData) return;
    HapticFeedback.mediumImpact();
    final snapshot = _session.reset();
    final s = AppStrings.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(s.sessionCleared),
          width: _snackBarWidth,
          duration: const Duration(seconds: 5),
          persist: false,
          action: SnackBarAction(
            label: s.undo,
            onPressed: () => _session.restore(snapshot),
          ),
        ),
      );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          width: _snackBarWidth,
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: Brand.sun),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  double get _snackBarWidth =>
      math.min(MediaQuery.sizeOf(context).width - 32, 460);

  Map<ShortcutActivator, VoidCallback> get _shortcuts => {
    for (var digit = 0; digit <= 9; digit++)
      CharacterActivator('$digit'): () => _appendDigit(digit),
    const SingleActivator(LogicalKeyboardKey.backspace): _deleteDigit,
    const SingleActivator(LogicalKeyboardKey.delete): _clearWords,
    const SingleActivator(LogicalKeyboardKey.space): _toggleTimer,
    const SingleActivator(LogicalKeyboardKey.enter): _calculate,
    const SingleActivator(LogicalKeyboardKey.numpadEnter): _calculate,
  };

  @override
  Widget build(BuildContext context) {
    final actions = _Actions(
      onToggle: _toggleTimer,
      onReset: _reset,
      onDigit: _appendDigit,
      onDelete: _deleteDigit,
      onClear: _clearWords,
      onCalculate: _calculate,
      onInfo: () => showAboutSheet(context),
    );

    return KeepScreenOn(
      session: _session,
      wakeLock: widget.wakeLock,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Brand.peach,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          body: CallbackShortcuts(
            bindings: _shortcuts,
            child: Focus(
              autofocus: true,
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) => _ResponsiveBody(
                    constraints: constraints,
                    session: _session,
                    actions: actions,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Actions {
  const _Actions({
    required this.onToggle,
    required this.onReset,
    required this.onDigit,
    required this.onDelete,
    required this.onClear,
    required this.onCalculate,
    required this.onInfo,
  });

  final VoidCallback onToggle;
  final VoidCallback onReset;
  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;
  final VoidCallback onClear;
  final VoidCallback onCalculate;
  final VoidCallback onInfo;
}

class _ResponsiveBody extends StatelessWidget {
  const _ResponsiveBody({
    required this.constraints,
    required this.session,
    required this.actions,
  });

  final BoxConstraints constraints;
  final ReadingSession session;
  final _Actions actions;

  // Shortest landscape window in which the keypad keys stay 44 px tall.
  static const _landscapeMinHeight = 332.0;
  static const _portraitMaxWidth = 620.0;
  static const _landscapeMaxWidth = 1240.0;

  @override
  Widget build(BuildContext context) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final landscape = width >= 560 && width > height * 1.15;

    if (landscape) {
      final layoutHeight = math.max(height, _landscapeMinHeight);
      final k = math
          .min(layoutHeight / 400, width / 820)
          .clamp(0.8, 1.45)
          .toDouble();
      final content = UiScale(
        factor: k,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _landscapeMaxWidth,
              maxHeight: 640 * k,
            ),
            child: _LandscapeLayout(session: session, actions: actions),
          ),
        ),
      );
      if (layoutHeight <= height) return content;
      return SingleChildScrollView(
        child: SizedBox(height: layoutHeight, child: content),
      );
    }

    final contentWidth = math.min(width, _portraitMaxWidth);
    final k = math
        .min(contentWidth / 390, height / 780)
        .clamp(0.78, 1.4)
        .toDouble();
    final sideRoom = (width - contentWidth) / 2;

    // Fits the screen exactly when it can; scrolls only when the keypad would
    // otherwise get too small to tap.
    final content = UiScale(
      factor: k,
      child: SingleChildScrollView(
        child: Center(
          child: SizedBox(
            width: contentWidth,
            child: _PortraitLayout(
              session: session,
              actions: actions,
              viewportHeight: height,
            ),
          ),
        ),
      ),
    );
    if (sideRoom < 170) return content;

    // Wide windows (desktop browsers, tablets) get clinic characters in the
    // empty margins.
    final size = math.min(sideRoom * 0.8, 260.0);
    return Stack(
      children: [
        Positioned(
          left: (sideRoom - size) / 2,
          bottom: height * 0.1,
          child: Image.asset(
            BrandAssets.reader,
            width: size,
            excludeFromSemantics: true,
          ),
        ),
        Positioned(
          right: (sideRoom - size) / 2,
          top: height * 0.16,
          child: Image.asset(
            BrandAssets.glasses,
            width: size * 0.9,
            excludeFromSemantics: true,
          ),
        ),
        Positioned.fill(child: content),
      ],
    );
  }
}

class _PortraitLayout extends StatelessWidget {
  const _PortraitLayout({
    required this.session,
    required this.actions,
    required this.viewportHeight,
  });

  final ReadingSession session;
  final _Actions actions;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final padding = EdgeInsets.fromLTRB(16 * k, 4 * k, 16 * k, 12 * k);
    return Padding(
      padding: padding,
      child: FillColumn(
        fillIndex: 2,
        minFillHeight: WordsCard.minHeight(k),
        minHeight: viewportHeight - padding.vertical,
        spacing: 12 * k,
        children: [
          SizedBox(
            height: 44 * k,
            child: BrandHeader(onInfo: actions.onInfo),
          ),
          TimerCard(
            session: session,
            onToggle: actions.onToggle,
            onReset: actions.onReset,
          ),
          WordsCard(
            session: session,
            onDigit: actions.onDigit,
            onDelete: actions.onDelete,
            onClear: actions.onClear,
            onCalculate: actions.onCalculate,
          ),
          ResultCard(session: session, layout: ResultLayout.horizontal),
        ],
      ),
    );
  }
}

class _LandscapeLayout extends StatelessWidget {
  const _LandscapeLayout({required this.session, required this.actions});

  final ReadingSession session;
  final _Actions actions;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final gap = 12 * k;
    return Padding(
      padding: EdgeInsets.fromLTRB(14 * k, 6 * k, 14 * k, 12 * k),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 10,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final headerHeight = 48 * k;
                // Tall windows show the clinic's characters under the timer.
                final showGroup =
                    constraints.maxHeight - headerHeight >= 440 * k;
                final timer = TimerCard(
                  session: session,
                  onToggle: actions.onToggle,
                  onReset: actions.onReset,
                  fill: !showGroup,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: headerHeight,
                      child: BrandHeader(onInfo: actions.onInfo),
                    ),
                    SizedBox(height: gap / 2),
                    if (showGroup) ...[
                      timer,
                      SizedBox(height: gap),
                      Expanded(
                        child: Image.asset(
                          BrandAssets.group,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ] else
                      Expanded(child: timer),
                  ],
                );
              },
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            flex: 11,
            child: Padding(
              padding: EdgeInsets.only(top: 6 * k),
              child: WordsCard(
                session: session,
                onDigit: actions.onDigit,
                onDelete: actions.onDelete,
                onClear: actions.onClear,
                onCalculate: actions.onCalculate,
              ),
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            flex: 8,
            child: Padding(
              padding: EdgeInsets.only(top: 6 * k),
              child: ResultCard(
                session: session,
                layout: ResultLayout.vertical,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
