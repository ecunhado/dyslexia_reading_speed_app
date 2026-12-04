import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../ui_scale.dart';

enum ButtonTone { sky, coral, navy, ghostOnDark }

/// Large rounded button with an icon and a label.
class BrandButton extends StatelessWidget {
  const BrandButton({
    super.key,
    required this.label,
    required this.icon,
    required this.tone,
    required this.onPressed,
    this.height,
  });

  final String label;
  final IconData icon;
  final ButtonTone tone;
  final VoidCallback? onPressed;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    // Labels sit in navy on the bright fills to keep a readable contrast.
    final (Color background, Color foreground, Color? border) = switch (tone) {
      ButtonTone.sky => (Brand.blue, Brand.navy, null),
      ButtonTone.coral => (Brand.orange, Brand.navy, null),
      ButtonTone.navy => (Brand.navy, Colors.white, null),
      ButtonTone.ghostOnDark => (
        Colors.white.withValues(alpha: 0.08),
        Colors.white,
        Colors.white.withValues(alpha: 0.3),
      ),
    };
    final ghost = tone == ButtonTone.ghostOnDark;

    return SizedBox(
      width: double.infinity,
      height: height ?? 50 * k,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: ghost
              ? Colors.white.withValues(alpha: 0.04)
              : background.withValues(alpha: 0.45),
          disabledForegroundColor: ghost
              ? Colors.white.withValues(alpha: 0.35)
              : foreground.withValues(alpha: 0.55),
          side: border == null
              ? null
              : BorderSide(
                  color: onPressed == null
                      ? Colors.white.withValues(alpha: 0.12)
                      : border,
                ),
          padding: EdgeInsets.symmetric(horizontal: 14 * k),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14 * k),
          ),
          textStyle: displayStyle(15 * k, letterSpacing: 0.2),
          elevation: 0,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22 * k),
              SizedBox(width: 8 * k),
              Text(label, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }
}
