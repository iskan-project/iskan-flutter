import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/core/theme/app_typography.dart';
import 'package:iskan_project/widgets/logo_widget.dart';
import 'package:iskan_project/widgets/page_view_indicator.dart';

class OnboardingSlideData {
  final String title;
  final String subtitle;
  final String? imageAsset;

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 860;
        if (isWide) {
          return _buildDesktopSplit(context, constraints);
        }
        return _buildMobileStacked(context, constraints);
      },
    );
  }

  Widget _buildDesktopSplit(BuildContext context, BoxConstraints constraints) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppLogo(showArabic: true),
                      const SizedBox(height: 28),
                      PageViewIndicator(
                        count: totalCount,
                        currentIndex: currentIndex,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        item.title,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        item.subtitle,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: _buildImage(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileStacked(BuildContext context, BoxConstraints constraints) {
    final availableHeight = constraints.maxHeight;
    final imageHeight = (availableHeight * 0.54).clamp(180.0, 460.0);

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: imageHeight,
          child: _buildImage(),
        ),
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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PageViewIndicator(
                    count: totalCount,
                    currentIndex: currentIndex,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    item.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.fluidFontSize(min: 21, max: 26),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.3,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.fluidFontSize(min: 13.5, max: 15.5),
                      color: AppColors.textSecondary,
                      height: 1.55,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage() {
    if (item.imageAsset != null && item.imageAsset!.isNotEmpty) {
      return Container(
        color: AppColors.surface,
        child: Image.asset(
          item.imageAsset!,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder(),
        ),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.surface,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 48,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: 8),
          Text(
            'مكان الصورة',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
