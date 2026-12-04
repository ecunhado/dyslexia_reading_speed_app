import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import '../../theme/brand.dart';
import '../ui_scale.dart';

/// Clinic logo, app title, language switch and the "How it works" button.
/// Drops the title, then shrinks the language switch, as space runs out.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.onInfo});

  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final s = AppStrings.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final logoHeight = 34 * k;
        final logoWidth = logoHeight * BrandAssets.logoAspectRatio;
        // Icon buttons never get smaller than the minimum touch target.
        final buttonWidth = math.max(kMinInteractiveDimension, 26 * k + 16);
        final segmentedWidth = LanguageToggle.segmentedWidth(context);
        final width = constraints.maxWidth;

        final segmented =
            width >= logoWidth + segmentedWidth + 4 * k + buttonWidth + 8 * k;
        final controlsWidth =
            (segmented ? segmentedWidth : buttonWidth) + 4 * k + buttonWidth;
        final room = width - logoWidth - controlsWidth;
        final title = room >= 270 * k
            ? s.appTitle.toUpperCase()
            : room >= 140 * k
            ? s.appTitleTwoLines.toUpperCase()
            : null;

        final logo = Image.asset(
          BrandAssets.logo,
          height: logoHeight,
          width: logoWidth,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          semanticLabel: s.clinicName,
        );

        return Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  if (title == null)
                    // Shrinks rather than overflowing on very narrow screens.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: logo,
                      ),
                    )
                  else ...[
                    logo,
                    Container(
                      width: 1.5,
                      height: logoHeight * 0.85,
                      margin: EdgeInsets.symmetric(horizontal: 14 * k),
                      color: Brand.navy.withValues(alpha: 0.16),
                    ),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: displayStyle(
                          11 * k,
                          weight: FontWeight.w700,
                          color: Brand.navy,
                          letterSpacing: 1.6 * k,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            LanguageToggle(compact: !segmented),
            SizedBox(width: 4 * k),
            IconButton(
              onPressed: onInfo,
              tooltip: s.howItWorks,
              iconSize: 26 * k,
              icon: const Icon(Icons.info_outline_rounded),
            ),
          ],
        );
      },
    );
  }
}

/// PT | EN switch, or a translate button with a menu when space is short.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, this.compact = false});

  final bool compact;

  static TextStyle _codeStyle(double k, Color color) => displayStyle(
    12.5 * k,
    weight: FontWeight.w700,
    color: color,
    letterSpacing: 0.8,
  );

  /// Width of the PT | EN switch, measured with the current text scale.
  static double segmentedWidth(BuildContext context) {
    final k = UiScale.of(context);
    final s = AppStrings.of(context);
    var width = 6 * k + 2; // outer padding and border
    for (final language in AppLanguage.values) {
      final painter = TextPainter(
        text: TextSpan(
          text: s.languageCode(language),
          style: _codeStyle(k, Brand.navy),
        ),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      width += painter.width + 24 * k;
      painter.dispose();
    }
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final scope = AppScope.of(context);
    final s = scope.strings;

    if (compact) {
      return PopupMenuButton<AppLanguage>(
        tooltip: s.languageLabel,
        initialValue: scope.language,
        onSelected: scope.onLanguageChanged,
        icon: Icon(Icons.translate_rounded, size: 24 * k, color: Brand.navy),
        itemBuilder: (context) => [
          for (final language in AppLanguage.values)
            CheckedPopupMenuItem(
              value: language,
              checked: language == scope.language,
              child: Text(s.languageName(language)),
            ),
        ],
      );
    }

    return Semantics(
      label: s.languageLabel,
      container: true,
      child: Container(
        padding: EdgeInsets.all(3 * k),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Brand.peachDeep),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final language in AppLanguage.values)
              _LanguageSegment(
                code: s.languageCode(language),
                name: s.languageName(language),
                selected: language == scope.language,
                onTap: () => scope.onLanguageChanged(language),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSegment extends StatelessWidget {
  const _LanguageSegment({
    required this.code,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(horizontal: 12 * k, vertical: 7 * k),
          decoration: BoxDecoration(
            color: selected ? Brand.navy : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            code,
            style: LanguageToggle._codeStyle(
              k,
              selected ? Colors.white : Brand.navy,
            ),
          ),
        ),
      ),
    );
  }
}
