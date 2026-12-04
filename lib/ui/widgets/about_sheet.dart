import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import '../../theme/brand.dart';

Future<void> showAboutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const AboutSheet(),
  );
}

/// How the app works, the formula, keyboard shortcuts and credits.
class AboutSheet extends StatelessWidget {
  const AboutSheet({super.key});

  bool get _hasKeyboard =>
      kIsWeb ||
      const {
        TargetPlatform.linux,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }.contains(defaultTargetPlatform);

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Image.asset(
                BrandAssets.reader,
                height: 96,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.howItWorks,
                      style: displayStyle(
                        22,
                        weight: FontWeight.w800,
                        color: Brand.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.aboutIntro,
                      style: bodyStyle(16, color: Brand.slate, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          for (final (index, step) in s.aboutSteps.indexed)
            _Step(number: index + 1, text: step),
          const SizedBox(height: 8),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.formula,
                  style: displayStyle(
                    15,
                    weight: FontWeight.w700,
                    color: Brand.navy,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.formulaExample,
                  style: bodyStyle(15, color: Brand.slate),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.timer_outlined,
                        size: 18,
                        color: Brand.blueDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.wholeSecondsNote,
                        style: bodyStyle(15, color: Brand.ink, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_hasKeyboard) ...[
            const SizedBox(height: 12),
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.shortcutsTitle.toUpperCase(),
                    style: displayStyle(
                      12,
                      color: Brand.navy,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 10,
                    children: [
                      for (final (key, action) in s.shortcuts)
                        _Shortcut(keyLabel: key, action: action),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(color: Brand.peachDeep, height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Image.asset(
                BrandAssets.logo,
                height: 30,
                semanticLabel: s.clinicName,
              ),
              const Spacer(),
              TextButton(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: s.appTitle,
                  applicationIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Image.asset(BrandAssets.sun, height: 56),
                  ),
                  applicationLegalese: s.artworkCredit,
                ),
                child: Text(s.licenses),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'clinicadedislexia.com · ${s.artworkCredit}',
            style: bodyStyle(13, color: Brand.slate, height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Brand.navy,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: displayStyle(13, color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                text,
                style: bodyStyle(16, color: Brand.ink, height: 1.35),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Brand.peachDeep),
      ),
      child: child,
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.keyLabel, required this.action});

  final String keyLabel;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Brand.cloud,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Brand.line),
          ),
          child: Text(
            keyLabel,
            style: displayStyle(
              12.5,
              weight: FontWeight.w600,
              color: Brand.navy,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(action, style: bodyStyle(15, color: Brand.slate)),
      ],
    );
  }
}
