import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import '../../session/reading_session.dart';
import '../../session/time_format.dart';
import '../../theme/brand.dart';
import '../ui_scale.dart';
import 'brand_card.dart';
import 'section_title.dart';

enum ResultLayout {
  /// Score on the left, character on the right (portrait).
  horizontal,

  /// Score on top, character below, filling the height (landscape).
  vertical,
}

/// Blue panel with the words-per-minute score.
class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.session, required this.layout});

  final ReadingSession session;
  final ResultLayout layout;

  String _nextStep(AppStrings s) {
    if (session.isRunning) return s.hintStop;
    if (session.elapsed < ReadingSession.minimumTime) return s.hintStart;
    if (session.words == 0) return s.hintWords;
    return s.hintCalculate;
  }

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final s = AppStrings.of(context);
    final horizontal = layout == ResultLayout.horizontal;

    return BrandCard(
      tone: CardTone.blue,
      padding: horizontal
          ? EdgeInsets.fromLTRB(18 * k, 14 * k, 14 * k, 14 * k)
          : EdgeInsets.all(18 * k),
      child: ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          final result = session.result;
          final outdated = session.isResultOutdated;
          final title = SectionTitle(title: s.scoreTitle, color: Colors.white);
          final score = ScoreValue(
            result: result,
            outdated: outdated,
            fontSize: (horizontal ? 46 : 56) * k,
          );
          final caption = _ScoreCaption(
            result: result,
            outdated: outdated,
            hint: _nextStep(s),
            // One line in portrait, so the card keeps its height and the
            // keypad above it does not move when a score comes in.
            singleLine: horizontal,
          );

          if (horizontal) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      SizedBox(height: 6 * k),
                      score,
                      SizedBox(height: 4 * k),
                      caption,
                    ],
                  ),
                ),
                SizedBox(width: 8 * k),
                ResultMascot(result: result, height: 88 * k),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title,
              SizedBox(height: 10 * k),
              score,
              SizedBox(height: 6 * k),
              caption,
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final height = [
                      constraints.maxHeight - 8 * k,
                      constraints.maxWidth / 1.5,
                      230 * k,
                    ].reduce(math.min);
                    if (height < 56 * k) return const SizedBox.shrink();
                    return Align(
                      alignment: Alignment.bottomRight,
                      child: ResultMascot(result: result, height: height),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The score, counting up when a new one is calculated.
class ScoreValue extends StatelessWidget {
  const ScoreValue({
    super.key,
    required this.result,
    required this.outdated,
    required this.fontSize,
  });

  final ReadingResult? result;
  final bool outdated;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final result = this.result;
    final style = displayStyle(
      fontSize,
      weight: FontWeight.w800,
      color: Colors.white,
      height: 1.05,
      tabularFigures: true,
    );
    final unitStyle = displayStyle(
      fontSize * 0.36,
      weight: FontWeight.w600,
      color: Colors.white.withValues(alpha: 0.85),
      letterSpacing: 0.5,
    );

    final Widget value;
    if (result == null) {
      value = Text(
        '—',
        style: style.copyWith(color: Colors.white.withValues(alpha: 0.7)),
      );
    } else {
      value = TweenAnimationBuilder<double>(
        key: ObjectKey(result),
        tween: Tween(begin: 0, end: result.roundedWordsPerMinute.toDouble()),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, shown, _) => Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${shown.round()}'),
              TextSpan(text: ' ${s.wpmUnit}', style: unitStyle),
            ],
          ),
          style: style,
          maxLines: 1,
        ),
      );
    }

    return Semantics(
      liveRegion: result != null,
      label: result == null
          ? null
          : s.scoreSemantics(result.roundedWordsPerMinute),
      excludeSemantics: result != null,
      child: AnimatedOpacity(
        opacity: outdated ? 0.5 : 1,
        duration: const Duration(milliseconds: 200),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: value,
        ),
      ),
    );
  }
}

/// What the score was calculated from, that it is out of date, or the next
/// step while there is no score.
class _ScoreCaption extends StatelessWidget {
  const _ScoreCaption({
    required this.result,
    required this.outdated,
    required this.hint,
    required this.singleLine,
  });

  final ReadingResult? result;
  final bool outdated;
  final String hint;

  /// Shrinks long text to keep it on one line instead of wrapping.
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final s = AppStrings.of(context);
    final result = this.result;
    final style = bodyStyle(
      14.5 * k,
      weight: FontWeight.w600,
      color: Colors.white.withValues(alpha: 0.9),
      height: 1.25,
    );

    Widget text(String value, {TextStyle? override}) => Text(
      value,
      style: override ?? style,
      maxLines: singleLine ? 1 : 2,
      overflow: singleLine ? TextOverflow.visible : TextOverflow.ellipsis,
      softWrap: !singleLine,
    );

    final Widget content;
    if (result == null) {
      content = text(hint);
    } else if (outdated) {
      final icon = Icon(Icons.refresh_rounded, size: 16 * k, color: Brand.sun);
      final message = text(
        s.resultOutdated,
        override: style.copyWith(color: Colors.white),
      );
      content = Row(
        mainAxisSize: singleLine ? MainAxisSize.min : MainAxisSize.max,
        children: [
          icon,
          SizedBox(width: 5 * k),
          if (singleLine) message else Expanded(child: message),
        ],
      );
    } else {
      content = text(
        // The whole seconds the score was calculated from, e.g. 00:16.
        s.resultBasis(result.words, splitElapsed(result.elapsed).clock),
      );
    }

    if (!singleLine) return content;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: content,
    );
  }
}

/// Clinic character beside the score: the magnifying-glass character while
/// waiting, the sun holding a result sheet once there is a score. It hops
/// whenever a new score comes in.
class ResultMascot extends StatefulWidget {
  const ResultMascot({super.key, required this.result, required this.height});

  final ReadingResult? result;
  final double height;

  @override
  State<ResultMascot> createState() => _ResultMascotState();
}

class _ResultMascotState extends State<ResultMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(ResultMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.result != null && !identical(widget.result, oldWidget.result)) {
      _hop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waiting = widget.result == null;
    final asset = waiting ? BrandAssets.magnifier : BrandAssets.sun;
    // Same box for both characters so the text beside it does not move.
    return SizedBox(
      width: widget.height * 1.5,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _hop,
        builder: (context, child) {
          final t = _hop.value;
          return Transform.translate(
            offset: Offset(0, -math.sin(t * math.pi) * widget.height * 0.14),
            child: Transform.rotate(
              angle: math.sin(t * math.pi * 2) * 0.06,
              child: child,
            ),
          );
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            alignment: Alignment.bottomCenter,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: Align(
            key: ValueKey(asset),
            alignment: Alignment.bottomRight,
            child: Image.asset(
              asset,
              height: waiting ? widget.height * 0.92 : widget.height,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
