import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';

/// Unified fluid & adaptive typography system for ISKAN (Web + Mobile).
///
/// Scales font sizes smoothly between [minSize] and [maxSize] based on the
/// current viewport width, applies a restrained [webScale] for headings on
/// larger web screens, and clamps [MediaQuery.textScalerOf] for accessibility
/// without breaking Arabic layouts or buttons.
abstract final class AppTypography {
  static const double _minViewport = 360;
  static const double _maxViewport = 1280;

  /// Accessibility text scaler safety bounds.
  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.30;

  /// Compute a clamped fluid font size for a given [width].
  static double fluidForWidth({
    required double width,
    required double minSize,
    required double maxSize,
    double webScale = 1.0,
  }) {
    final t = ((width - _minViewport) / (_maxViewport - _minViewport))
        .clamp(0.0, 1.0);
    final base = minSize + (maxSize - minSize) * t;
    final scaled = (kIsWeb && width >= AppBreakpoints.mobile)
        ? base * webScale
        : base;
    return scaled.clamp(minSize, maxSize * (kIsWeb ? webScale : 1.0));
  }

  /// Return a clamped [TextScaler] that respects user accessibility settings
  /// while preventing Arabic text overflow inside buttons and form fields.
  static TextScaler safeTextScaler(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return scaler.clamp(
      minScaleFactor: minTextScale,
      maxScaleFactor: maxTextScale,
    );
  }

  /// Build a fluid [TextTheme] synchronized with the current viewport width.
  static TextTheme buildTextTheme(double width) {
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 26,
          maxSize: 34,
          webScale: 1.06,
        ),
        fontWeight: FontWeight.w800,
        height: 1.25,
        letterSpacing: 0,
        color: AppColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 22,
          maxSize: 28,
          webScale: 1.06,
        ),
        fontWeight: FontWeight.w800,
        height: 1.3,
        letterSpacing: 0,
        color: AppColors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 19,
          maxSize: 24,
          webScale: 1.05,
        ),
        fontWeight: FontWeight.w700,
        height: 1.35,
        letterSpacing: 0,
        color: AppColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 17,
          maxSize: 20,
          webScale: 1.04,
        ),
        fontWeight: FontWeight.w700,
        height: 1.35,
        letterSpacing: 0,
        color: AppColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 15,
          maxSize: 17,
        ),
        fontWeight: FontWeight.w700,
        height: 1.4,
        letterSpacing: 0,
        color: AppColors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 13.5,
          maxSize: 15,
        ),
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0,
        color: AppColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 14.5,
          maxSize: 16,
        ),
        fontWeight: FontWeight.w400,
        height: 1.6,
        letterSpacing: 0,
        color: AppColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 13.5,
          maxSize: 15,
        ),
        fontWeight: FontWeight.w400,
        height: 1.55,
        letterSpacing: 0,
        color: AppColors.textSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 12,
          maxSize: 13,
        ),
        fontWeight: FontWeight.w400,
        height: 1.45,
        letterSpacing: 0,
        color: AppColors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 14,
          maxSize: 15.5,
        ),
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: 0,
      ),
      labelMedium: TextStyle(
        fontSize: fluidForWidth(
          width: width,
          minSize: 12,
          maxSize: 13.5,
        ),
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0,
      ),
    );
  }
}

extension FluidTypographyContext on BuildContext {
  /// Calculate a clamped fluid font size based on the current viewport width.
  double fluidFontSize({
    required double min,
    required double max,
    double webScale = 1.0,
  }) {
    return AppTypography.fluidForWidth(
      width: MediaQuery.sizeOf(this).width,
      minSize: min,
      maxSize: max,
      webScale: webScale,
    );
  }

  TextTheme get textStyles => Theme.of(this).textTheme;
}

/// Convenience widget for fluid, overflow-safe Arabic text.
class ResponsiveText extends StatelessWidget {
  final String text;
  final double minSize;
  final double maxSize;
  final double webScale;
  final FontWeight? fontWeight;
  final Color? color;
  final double? height;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const ResponsiveText(
    this.text, {
    super.key,
    required this.minSize,
    required this.maxSize,
    this.webScale = 1.0,
    this.fontWeight,
    this.color,
    this.height = 1.4,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final size = context.fluidFontSize(
      min: minSize,
      max: maxSize,
      webScale: webScale,
    );

    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
      softWrap: true,
      style: TextStyle(
        fontSize: size,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: 0,
      ),
    );
  }
}
