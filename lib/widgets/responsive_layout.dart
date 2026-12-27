import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';

/// Centers its [child] inside a [ConstrainedBox] on tablet/desktop screens
/// while keeping full mobile width on narrow screens.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.contentMaxWidth,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  const ResponsiveContainer.form({
    super.key,
    required this.child,
    this.padding,
    this.alignment = Alignment.center,
  }) : maxWidth = AppBreakpoints.formMaxWidth;

  const ResponsiveContainer.reading({
    super.key,
    required this.child,
    this.padding,
    this.alignment = Alignment.topCenter,
  }) : maxWidth = AppBreakpoints.readingMaxWidth;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );
    return Align(alignment: alignment, child: content);
  }
}

/// Renders a clean bordered card around forms on tablet/desktop web screens,
/// while keeping a flat native mobile feel on narrow screens.
class ResponsiveCardShell extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry mobilePadding;
  final EdgeInsetsGeometry desktopPadding;

  const ResponsiveCardShell({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.formMaxWidth,
    this.mobilePadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    this.desktopPadding = const EdgeInsets.all(28),
  });

  @override
  Widget build(BuildContext context) {
    final isWide = !context.isMobile;

    return ResponsiveContainer(
      maxWidth: maxWidth,
      alignment: Alignment.center,
      padding: isWide ? const EdgeInsets.symmetric(horizontal: 24, vertical: 32) : EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        padding: isWide ? desktopPadding : mobilePadding,
        decoration: isWide
            ? BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              )
            : null,
        child: child,
      ),
    );
  }
}

/// Helper builder exposing the current [ScreenSize] breakpoint and width.
class ResponsiveLayout extends StatelessWidget {
  final Widget Function(BuildContext context, BoxConstraints constraints) mobile;
  final Widget Function(BuildContext context, BoxConstraints constraints)? tablet;
  final Widget Function(BuildContext context, BoxConstraints constraints)? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = AppBreakpoints.fromWidth(constraints.maxWidth);
        if (size == ScreenSize.desktop && desktop != null) {
          return desktop!(context, constraints);
        }
        if (size == ScreenSize.tablet && tablet != null) {
          return tablet!(context, constraints);
        }
        return mobile(context, constraints);
      },
    );
  }
}

/// Navigation destination descriptor used by [AdaptiveScaffold].
class AdaptiveNavDestination {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const AdaptiveNavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Uses [BottomNavigationBar] on mobile (`< 600px`) and [NavigationRail] on
/// tablet/desktop (`>= 600px`, extended on wide desktop `>= 1080px`).
class AdaptiveScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget? drawer;
  final Widget body;
  final List<AdaptiveNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? railLeading;
  final Widget? railTrailing;

  const AdaptiveScaffold({
    super.key,
    this.appBar,
    this.drawer,
    required this.body,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.railLeading,
    this.railTrailing,
  });

  @override
  Widget build(BuildContext context) {
    final width = context.screenWidth;
    final useRail = width >= AppBreakpoints.mobile;
    final extendRail = width >= 1080;

    if (!useRail) {
      return Scaffold(
        appBar: appBar,
        drawer: drawer,
        body: body,
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey.shade600,
          currentIndex: selectedIndex,
          onTap: onDestinationSelected,
          items: destinations
              .map(
                (d) => BottomNavigationBarItem(
                  icon: Icon(d.icon),
                  activeIcon: Icon(d.selectedIcon),
                  label: d.label,
                ),
              )
              .toList(),
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      drawer: drawer,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NavigationRail(
            extended: extendRail,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            labelType: extendRail
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            leading: railLeading,
            trailing: railTrailing,
            destinations: destinations
                .map(
                  (d) => NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
                )
                .toList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}
