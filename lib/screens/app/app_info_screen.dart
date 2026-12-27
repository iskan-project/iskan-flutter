import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/widgets/logo_widget.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';

class AppInfoScreen extends StatefulWidget {
  const AppInfoScreen({super.key});

  @override
  State<AppInfoScreen> createState() => _AppInfoScreenState();
}

class _AppInfoScreenState extends State<AppInfoScreen> {
  static const Color _primaryGreen = AppColors.primary;
  static const Color _darkInk = AppColors.textPrimary;
  static const Color _mutedText = Color(0xFF4B5563);
  static const Color _surfaceBg = Color(0xFFF6F8F7);
  static const Color _borderColor = AppColors.border;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = context.horizontalPadding;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _surfaceBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: _darkInk,
          elevation: 0,
          centerTitle: true,
          title: const Text('عن التطبيق'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _borderColor),
          ),
        ),
        body: SingleChildScrollView(
          child: ResponsiveContainer.reading(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    children: [
                      const AppLogo(
                        fontSize: 22,
                        iconSize: 44,
                        showArabic: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'ISKAN',
                              style: textTheme.titleMedium?.copyWith(
                                color: _darkInk,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'عقارك أقرب إليك',
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: _primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إسكان هو تطبيق عقاري يهدف إلى تسهيل البحث عن العقارات المعروضة للبيع والإيجار في قطاع غزة، من خلال جمع أصحاب العقارات والباحثين عنها في مكان واحد.',
                        style: textTheme.bodyLarge?.copyWith(
                          color: _darkInk,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'يتيح لك التطبيق تصفح العقارات، والاطلاع على الصور والتفاصيل والأسعار، وحفظ العقارات المفضلة، وإرسال الاستفسارات وطلب مواعيد المعاينة مباشرة من المالك.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: _mutedText,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'كما يتيح لأصحاب العقارات إضافة إعلاناتهم وإدارتها بسهولة، مع مراجعة الإعلانات قبل نشرها للمساعدة في تحسين جودة المحتوى.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: _mutedText,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'نسعى في إسكان إلى جعل تجربة البحث عن العقار أكثر سهولة ووضوحًا، مع الحفاظ على خصوصية المستخدمين.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: _mutedText,
                          height: 1.65,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: _primaryGreen.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'إسكان، خطوتك الأولى نحو عقارك المناسب',
                    textAlign: TextAlign.center,
                    style: textTheme.labelLarge?.copyWith(
                      color: _primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
