import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../ui_scale.dart';

enum CardTone { navy, light, blue }

/// Rounded panel in one of the website's three block styles: the navy
/// statistics band, white content, and the blue contact blocks.
class BrandCard extends StatelessWidget {
  const BrandCard({
    super.key,
    required this.tone,
    required this.padding,
    required this.child,
  });

  final CardTone tone;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final radius = BorderRadius.circular(22 * k);
    final decoration = switch (tone) {
      CardTone.navy => BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Brand.navySoft, Brand.navy],
        ),
        boxShadow: [
          BoxShadow(
            color: Brand.navy.withValues(alpha: 0.24),
            blurRadius: 24 * k,
            offset: Offset(0, 10 * k),
          ),
        ],
      ),
      CardTone.light => BoxDecoration(
        borderRadius: radius,
        color: Colors.white,
        border: Border.all(color: Brand.peachDeep),
        boxShadow: [
          BoxShadow(
            color: Brand.navy.withValues(alpha: 0.06),
            blurRadius: 28 * k,
            offset: Offset(0, 10 * k),
          ),
        ],
      ),
      CardTone.blue => BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Brand.blueDeep, Brand.blue, Brand.blueLight],
          stops: [0, 0.6, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: Brand.blueDark.withValues(alpha: 0.28),
            blurRadius: 24 * k,
            offset: Offset(0, 10 * k),
          ),
        ],
      ),
    };

    return DecoratedBox(
      decoration: decoration,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (tone != CardTone.light) ...[
              Positioned(
                right: -64 * k,
                top: -76 * k,
                child: _Halo(size: 200 * k),
              ),
              Positioned(
                left: -40 * k,
                bottom: -90 * k,
                child: _Halo(size: 150 * k),
              ),
            ],
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.05),
      ),
    );
  }
}
