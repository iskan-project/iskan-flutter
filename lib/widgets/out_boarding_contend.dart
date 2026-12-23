import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/widgets/page_view_indicator.dart';

class OnboardingSlideData {
  final String title;
  final String subtitle;
  final String? imageAsset; // اتركه null حتى تضيف صورتك لاحقاً

  const OnboardingSlideData({
    required this.title,
    required this.subtitle,
    this.imageAsset,
  });
}

class OutBoardingContent extends StatelessWidget {
  final OnboardingSlideData item;
  final int totalCount;
  final int currentIndex;

  const OutBoardingContent({
    super.key,
    required this.item,
    required this.totalCount,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final imageHeight = screenHeight * 0.54;

    return Stack(
      children: [
        // مساحة الصورة العلوية (فارغة جاهزة لإضافة الصورة لاحقاً)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: imageHeight,
          child: item.imageAsset != null && item.imageAsset!.isNotEmpty
              ? Image.asset(
            item.imageAsset!,
            fit: BoxFit.cover,
          )
              : Container(
            color: AppColors.surface,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 48,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 8),
                Text(
                  'مكان الصورة (أضفها لاحقاً)',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),

        // الكرت الأبيض المنحني المتداخل مع الصورة
        Positioned(
          top: imageHeight - 36,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
            ),
            child: Column(
              children: [
                PageViewIndicator(
                  count: totalCount,
                  currentIndex: currentIndex,
                ),
                const SizedBox(height: 24),
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  item.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
