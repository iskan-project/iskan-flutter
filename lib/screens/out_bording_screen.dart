import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/widgets/out_boarding_contend.dart';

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
      imageAsset: 'lib/img/Image (1).png',
    ),
    OnboardingSlideData(
      title: 'تواصل مباشر مع الملاك',
      subtitle: 'أرسل استفساراتك واحفظ عقاراتك المفضلة للرجوع إليها في أي وقت.',
      imageAsset: 'lib/img/Image (2).png',
    ),
    OnboardingSlideData(
      title: 'إدارة ونشر أسرع وأوضح',
      subtitle: 'أضف إعلانك وتابع حالته خطوة بخطوة حتى النشر والاعتماد.',
      imageAsset: 'lib/img/Image (3).png',
    ),
  ];

  bool get _isLastPage => _currentIndex == _slides.length - 1;

  void _goNext() {
    if (_isLastPage) {
      if (widget.onFinish != null) {
        widget.onFinish!();
      } else {
        Navigator.of(context).pushReplacementNamed('/login_screen');
      }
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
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
              child: Padding(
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
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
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
