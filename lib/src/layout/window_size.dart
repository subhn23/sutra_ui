import 'package:flutter/widgets.dart';

/// Window size classes, following the widely used 600 / 840 dp breakpoints.
///
/// * [compact]  < 600: phones, portrait
/// * [medium]   600 to 839: tablets in portrait, large foldables
/// * [expanded] >= 840: tablets in landscape, laptops, desktops
enum WindowSize {
  compact,
  medium,
  expanded;

  static const mediumBreakpoint = 600.0;
  static const expandedBreakpoint = 840.0;

  static WindowSize fromWidth(double width) {
    if (width >= expandedBreakpoint) return expanded;
    if (width >= mediumBreakpoint) return medium;
    return compact;
  }

  /// Size class of the window that contains [context].
  static WindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  bool isAtLeast(WindowSize other) => index >= other.index;
}
