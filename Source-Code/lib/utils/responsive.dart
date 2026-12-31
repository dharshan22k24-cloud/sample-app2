import 'package:material_ui/material_ui.dart';

/// Responsive layout breakpoints for mobile, tablet, and desktop screens.
abstract final class Responsive {
  static const double mobileMax = 600;
  static const double tabletMax = 1024;

  static bool isMobile(double width) => width < mobileMax;
  static bool isTablet(double width) =>
      width >= mobileMax && width < tabletMax;
  static bool isDesktop(double width) => width >= tabletMax;

  /// Returns an appropriate content max width for the viewport size.
  static double maxContentWidth(double width) {
    if (isDesktop(width)) return 1120;
    if (isTablet(width)) return 860;
    return width;
  }

  /// Wraps content in a centered max-width container on tablet and desktop.
  static Widget constrain({
    required double viewportWidth,
    required Widget child,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth(viewportWidth)),
        child: child,
      ),
    );
  }
}
