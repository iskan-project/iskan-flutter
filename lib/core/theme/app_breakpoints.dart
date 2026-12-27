import 'package:flutter/material.dart';

enum ScreenSize { mobile, tablet, desktop }

abstract final class AppBreakpoints {
  /// `< 600px`: Mobile portrait (single column, BottomNavigationBar)
  static const double mobile = 600;

  /// `600px - 1024px`: Tablet / small laptop (2-column grid, NavigationRail)
  static const double tablet = 1024;

  /// `> 1024px`: Desktop / wide web (3-column grid, extended NavigationRail)
  static const double desktopWide = 1280;

  /// Max widths for centered containers on larger screens.
  static const double formMaxWidth = 480;
  static const double readingMaxWidth = 840;
  static const double contentMaxWidth = 1140;
  static const double wideContentMaxWidth = 1260;

  static ScreenSize fromWidth(double width) {
    if (width < mobile) return ScreenSize.mobile;
    if (width <= tablet) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }

  static int listingColumnsForWidth(double width) {
    if (width >= 1080) return 3;
    if (width >= 640) return 2;
    return 1;
  }
}

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  ScreenSize get breakpoint => AppBreakpoints.fromWidth(screenWidth);

  bool get isMobile => screenWidth < AppBreakpoints.mobile;
  bool get isTablet =>
      screenWidth >= AppBreakpoints.mobile &&
      screenWidth <= AppBreakpoints.tablet;
  bool get isDesktop => screenWidth > AppBreakpoints.tablet;

  /// Horizontal padding that grows smoothly with viewport width.
  double get horizontalPadding {
    if (isDesktop) return 32;
    if (isTablet) return 24;
    return 16;
  }

  int get listingGridColumns =>
      AppBreakpoints.listingColumnsForWidth(screenWidth);
}
