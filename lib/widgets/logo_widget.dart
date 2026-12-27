import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_typography.dart';

class AppLogo extends StatelessWidget {
  final double? fontSize;
  final double? iconSize;
  final Color textColor;
  final Color accentColor;
  final bool showArabic;
  final bool useImageAsset;

  static const String assetPath = 'lib/img/logo.png';

  const AppLogo({
    super.key,
    this.fontSize,
    this.iconSize,
    this.textColor = AppColors.textPrimary,
    this.accentColor = AppColors.primary,
    this.showArabic = false,
    this.useImageAsset = true,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedFontSize = fontSize ??
        context.fluidFontSize(min: 26, max: 36, webScale: 1.05);
    final resolvedIconSize = iconSize ??
        context.fluidFontSize(min: 32, max: 44, webScale: 1.05);

    Widget mark = useImageAsset
        ? ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              assetPath,
              width: resolvedIconSize,
              height: resolvedIconSize,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                showArabic ? Icons.home_rounded : Icons.home_outlined,
                size: resolvedIconSize,
                color: accentColor,
              ),
            ),
          )
        : Icon(
            showArabic ? Icons.home_rounded : Icons.home_outlined,
            size: resolvedIconSize,
            color: accentColor,
          );

    if (showArabic) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          mark,
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'إسكان',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: resolvedFontSize,
                fontWeight: FontWeight.w800,
                color: textColor,
                height: 1.2,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        mark,
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'ISKAN',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: resolvedFontSize,
              fontWeight: FontWeight.w800,
              color: textColor,
              height: 1.2,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}
