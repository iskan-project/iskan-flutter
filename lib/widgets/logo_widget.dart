import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';

class AppLogo extends StatelessWidget {
final double fontSize;
final double iconSize;
final Color textColor;
final Color accentColor;
final bool showArabic;

const AppLogo({
super.key,
this.fontSize = 36,
this.iconSize = 38,
this.textColor = AppColors.textPrimary,
this.accentColor = AppColors.primary,
this.showArabic = false,
});

@override
Widget build(BuildContext context) {
if (showArabic) {
return Row(
mainAxisSize: MainAxisSize.min,
children: [
Icon(
Icons.home_rounded,
size: iconSize,
color: accentColor,
),
const SizedBox(width: 8),
Text(
'إسكان',
style: TextStyle(
fontSize: fontSize,
fontWeight: FontWeight.w800,
color: textColor,git status
  git add .
  git commit -m "Backup before responsive web and fluid typography updates"
  git push

  letterSpacing: 0.5,
),
),
],
);
}

return Row(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.center,
children: [
Icon(
Icons.home_outlined,
size: iconSize,
color: accentColor,
),
const SizedBox(width: 6),
Text(
'ISKAN',
style: TextStyle(
fontSize: fontSize,
fontWeight: FontWeight.w800,
color: textColor,
letterSpacing: 1.5,
),
),
],
);
}
}
