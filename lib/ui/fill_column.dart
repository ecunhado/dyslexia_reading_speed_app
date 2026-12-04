import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A column that gives one child, [fillIndex], all the height left by the
/// others, but never less than [minFillHeight].
///
/// The other children keep their natural height. The column is at least
/// [minHeight] tall; when the children need more, it grows past it, so put
/// it in a scroll view. Unlike `Column` with `Expanded`, this keeps the
/// filling child usable on short screens instead of squeezing it.
class FillColumn extends MultiChildRenderObjectWidget {
  const FillColumn({
    super.key,
    required this.fillIndex,
    required this.minFillHeight,
    required this.minHeight,
    this.spacing = 0,
    required super.children,
  });

  final int fillIndex;
  final double minFillHeight;
  final double minHeight;
  final double spacing;

  @override
  RenderFillColumn createRenderObject(BuildContext context) => RenderFillColumn(
    fillIndex: fillIndex,
    minFillHeight: minFillHeight,
    minHeight: minHeight,
    spacing: spacing,
  );

  @override
  void updateRenderObject(BuildContext context, RenderFillColumn renderObject) {
    renderObject
      ..fillIndex = fillIndex
      ..minFillHeight = minFillHeight
      ..minHeight = minHeight
      ..spacing = spacing;
  }
}

class _FillColumnParentData extends ContainerBoxParentData<RenderBox> {}

class RenderFillColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FillColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FillColumnParentData> {
  RenderFillColumn({
    required this._fillIndex,
    required this._minFillHeight,
    required this._minHeight,
    required this._spacing,
  });

  int get fillIndex => _fillIndex;
  int _fillIndex;
  set fillIndex(int value) {
    if (value == _fillIndex) return;
    _fillIndex = value;
    markNeedsLayout();
  }

  double get minFillHeight => _minFillHeight;
  double _minFillHeight;
  set minFillHeight(double value) {
    if (value == _minFillHeight) return;
    _minFillHeight = value;
    markNeedsLayout();
  }

  double get minHeight => _minHeight;
  double _minHeight;
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  double get spacing => _spacing;
  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FillColumnParentData) {
      child.parentData = _FillColumnParentData();
    }
  }

  @override
  void performLayout() {
    final children = getChildrenAsList();
    final width = constraints.maxWidth;
    final natural = BoxConstraints.tightFor(width: width);

    var fixedHeight = spacing * math.max(children.length - 1, 0);
    for (var i = 0; i < children.length; i++) {
      if (i == fillIndex) continue;
      children[i].layout(natural, parentUsesSize: true);
      fixedHeight += children[i].size.height;
    }

    final target = math.max(minHeight, constraints.minHeight);
    if (fillIndex < children.length) {
      final fillHeight = math.max(minFillHeight, target - fixedHeight);
      children[fillIndex].layout(
        BoxConstraints.tightFor(width: width, height: fillHeight),
        parentUsesSize: true,
      );
    }

    var y = 0.0;
    for (final child in children) {
      (child.parentData! as _FillColumnParentData).offset = Offset(0, y);
      y += child.size.height + spacing;
    }
    final contentHeight = children.isEmpty ? 0.0 : y - spacing;
    size = constraints.constrain(Size(width, math.max(contentHeight, target)));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
