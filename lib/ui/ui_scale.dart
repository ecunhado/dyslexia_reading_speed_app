import 'package:flutter/widgets.dart';

/// Size multiplier for the current screen, so the layout grows on tablets
/// and tightens on short phones. Sizes in this app are written for a
/// 390 × 780 portrait phone and multiplied by [factor].
class UiScale extends InheritedWidget {
  const UiScale({super.key, required this.factor, required super.child});

  final double factor;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiScale>()?.factor ?? 1;

  @override
  bool updateShouldNotify(UiScale oldWidget) => oldWidget.factor != factor;
}
