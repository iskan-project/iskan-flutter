import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/widgets/out_boarding_contend.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';

class OutBoardingScreen extends StatefulWidget {
  final VoidCallback? onFinish;

  const OutBoardingScreen({
    super.key,
    this.onFinish,
  });

  @override
  State<OutBoardingScreen> createState() => _OutBoardingScreenState();
}

class _OutBoardingScreenState extends State<OutBoardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const List<OnboardingSlideData> _slides = [
    OnboardingSlideData(
      title: 'ابحث عن سكنك المناسب بسهولة',
      subtitle: 'تصفح الشقق والعقارات المتاحة بمواصفات واضحة وأسعار شفافة.',
      imageAsset: 'lib/img/pexels-kirti-phadke-316475723-17948130.jpg',
    ),
    OnboardingSlideData(
      title: 'تواصل مباشر مع الملاك',
      subtitle: 'أرسل استفساراتك واحفظ عقاراتك المفضلة للرجوع إليها في أي وقت.',
      imageAsset: 'lib/img/pexels-pixabay-276746.jpg',
    ),
    OnboardingSlideData(
      title: 'إدارة ونشر أسرع وأوضح',
      subtitle: 'أضف إعلانك وتابع حالته خطوة بخطوة حتى النشر والاعتماد.',
      imageAsset: 'lib/img/pexels-artbovich-7546648.jpg',
    ),
  ];

  bool get _isLastPage => _currentIndex == _slides.length - 1;

  void _finish() {
    if (widget.onFinish != null) {
      widget.onFinish!();
    } else {
      Navigator.of(context).pushReplacementNamed('/login_screen');
    }
  }

  void _goNext() {
    if (_isLastPage) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _goBack() {
    if (_currentIndex == 0) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = context.screenWidth >= 860;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            if (isWide)
              SafeArea(
                bottom: false,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: TextButton(
                      onPressed: _finish,
                      child: const Text('تخطي'),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) => OutBoardingContent(
                  item: _slides[index],
                  totalCount: _slides.length,
                  currentIndex: _currentIndex,
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: ResponsiveContainer(
                maxWidth: isWide ? AppBreakpoints.formMaxWidth : AppBreakpoints.contentMaxWidth,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    if (_currentIndex > 0) ...[
                      SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          onPressed: _goBack,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                          ),
                          child: const Text('رجوع'),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _goNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _isLastPage ? 'ابدأ الآن' : 'التالي',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: AppColors.background,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
