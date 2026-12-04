import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import '../../session/reading_session.dart';
import '../../theme/brand.dart';
import '../ui_scale.dart';
import 'brand_button.dart';
import 'brand_card.dart';
import 'section_title.dart';

/// White panel with the number of words read, a keypad and Calculate.
/// The keypad takes all the height left over.
class WordsCard extends StatelessWidget {
  const WordsCard({
    super.key,
    required this.session,
    required this.onDigit,
    required this.onDelete,
    required this.onClear,
    required this.onCalculate,
  });

  final ReadingSession session;
  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;
  final VoidCallback onClear;
  final VoidCallback onCalculate;

  /// Shortest the card can be with keys still [NumPad.minKeyHeight] tall:
  /// padding, count display, keypad and Calculate, with the gaps between.
  static double minHeight(double k) =>
      2 * 16 * k + 46 * k + 12 * k + NumPad.minHeight(k) + 12 * k + 50 * k;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final s = AppStrings.of(context);

    return BrandCard(
      tone: CardTone.light,
      padding: EdgeInsets.all(16 * k),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SectionTitle(title: s.wordsTitle, color: Brand.navy),
              ),
              SizedBox(width: 12 * k),
              ListenableBuilder(
                listenable: session,
                builder: (context, _) => WordsDisplay(words: session.words),
              ),
            ],
          ),
          SizedBox(height: 12 * k),
          Expanded(
            child: NumPad(
              onDigit: onDigit,
              onDelete: onDelete,
              onClear: onClear,
            ),
          ),
          SizedBox(height: 12 * k),
          BrandButton(
            label: s.calculate,
            icon: Icons.calculate_rounded,
            tone: ButtonTone.navy,
            onPressed: onCalculate,
          ),
        ],
      ),
    );
  }
}

/// The typed word count, in a field-like box.
class WordsDisplay extends StatelessWidget {
  const WordsDisplay({super.key, required this.words});

  final int words;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final empty = words == 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 46 * k,
      constraints: BoxConstraints(minWidth: 96 * k),
      padding: EdgeInsets.symmetric(horizontal: 14 * k),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: empty ? Brand.cloud : Brand.blueWash,
        borderRadius: BorderRadius.circular(12 * k),
        border: Border.all(
          color: empty ? Brand.line : Brand.blue.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$words',
          style: displayStyle(
            28 * k,
            weight: FontWeight.w700,
            color: empty ? Brand.mist : Brand.navy,
            tabularFigures: true,
          ),
        ),
      ),
    );
  }
}

/// 3 × 4 keypad: digits, clear and delete. Keys grow to fill the space.
class NumPad extends StatelessWidget {
  const NumPad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    required this.onClear,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;
  final VoidCallback onClear;

  /// Smallest comfortable touch target.
  static const minKeyHeight = 44.0;

  static double minHeight(double k) => 4 * minKeyHeight + 3 * 8 * k;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final s = AppStrings.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 8 * k;
        final keyHeight = ((constraints.maxHeight - 3 * gap) / 4)
            .clamp(0.0, 100 * k)
            .toDouble();
        final keyWidth = ((constraints.maxWidth - 2 * gap) / 3)
            .clamp(0.0, math.max(keyHeight * 2.6, 0.0))
            .toDouble();
        final fontSize = (keyHeight * 0.42).clamp(14.0, 34 * k).toDouble();
        final iconSize = (keyHeight * 0.4).clamp(16.0, 30 * k).toDouble();

        Widget digit(int value) => _PadKey(
          key: ValueKey('digit-$value'),
          width: keyWidth,
          height: keyHeight,
          background: Brand.cloud,
          splash: Brand.blue.withValues(alpha: 0.16),
          onTap: () => onDigit(value),
          child: Text(
            '$value',
            style: displayStyle(
              fontSize,
              weight: FontWeight.w600,
              color: Brand.navy,
              tabularFigures: true,
            ),
          ),
        );

        Widget row(List<Widget> keys) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            keys[0],
            SizedBox(width: gap),
            keys[1],
            SizedBox(width: gap),
            keys[2],
          ],
        );

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row([digit(1), digit(2), digit(3)]),
              SizedBox(height: gap),
              row([digit(4), digit(5), digit(6)]),
              SizedBox(height: gap),
              row([digit(7), digit(8), digit(9)]),
              SizedBox(height: gap),
              row([
                _PadKey(
                  key: const ValueKey('clear'),
                  width: keyWidth,
                  height: keyHeight,
                  background: Brand.pinkWash,
                  splash: Brand.pink.withValues(alpha: 0.35),
                  onTap: onClear,
                  child: Icon(
                    Icons.close_rounded,
                    size: iconSize,
                    color: Brand.pinkInk,
                    semanticLabel: s.clearWords,
                  ),
                ),
                digit(0),
                _PadKey(
                  key: const ValueKey('delete'),
                  width: keyWidth,
                  height: keyHeight,
                  background: Brand.blueWash,
                  splash: Brand.blue.withValues(alpha: 0.25),
                  onTap: onDelete,
                  onLongPress: onClear,
                  child: Icon(
                    Icons.backspace_outlined,
                    size: iconSize * 0.9,
                    color: Brand.blueDark,
                    semanticLabel: s.deleteDigit,
                  ),
                ),
              ]),
            ],
          ),
        );
      },
    );
  }
}

class _PadKey extends StatefulWidget {
  const _PadKey({
    super.key,
    required this.width,
    required this.height,
    required this.background,
    required this.splash,
    required this.onTap,
    required this.child,
    this.onLongPress,
  });

  final double width;
  final double height;
  final Color background;
  final Color splash;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  State<_PadKey> createState() => _PadKeyState();
}

class _PadKeyState extends State<_PadKey> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final radius = BorderRadius.circular(14 * k);
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Material(
          color: widget.background,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
            splashColor: widget.splash,
            highlightColor: widget.splash.withValues(alpha: 0.08),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}
