import 'package:flutter/material.dart';

class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  static const Color _primaryGreen = Color(0xFF16A34A);
  static const Color _darkInk = Color(0xFF111827);
  static const Color _mutedText = Color(0xFF4B5563);
  static const Color _surfaceBg = Color(0xFFF6F8F7);
  static const Color _borderColor = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _surfaceBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: _darkInk,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'عن التطبيق',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _borderColor),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _primaryGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.home_work_rounded,
                      color: _primaryGreen,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'إسكان | ISKAN',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _darkInk,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'عقارك أقرب إليك',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: _primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _borderColor),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إسكان هو تطبيق عقاري يهدف إلى تسهيل البحث عن العقارات المعروضة للبيع والإيجار في قطاع غزة، من خلال جمع أصحاب العقارات والباحثين عنها في مكان واحد.',
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.65,
                      color: _darkInk,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'يتيح لك التطبيق تصفح العقارات، والاطلاع على الصور والتفاصيل والأسعار، وحفظ العقارات المفضلة، وإرسال الاستفسارات وطلب مواعيد المعاينة مباشرة من المالك.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: _mutedText,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'كما يتيح لأصحاب العقارات إضافة إعلاناتهم وإدارتها بسهولة، مع مراجعة الإعلانات قبل نشرها للمساعدة في تحسين جودة المحتوى.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: _mutedText,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'نسعى في إسكان إلى جعل تجربة البحث عن العقار أكثر سهولة ووضوحًا، مع الحفاظ على خصوصية المستخدمين.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: _mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _primaryGreen.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'إسكان، خطوتك الأولى نحو عقارك المناسب',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _primaryGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
