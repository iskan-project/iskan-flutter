import 'package:flutter/material.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';

class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqsScreenState extends State<FaqsScreen> {
  static const Color _primaryGreen = AppColors.primary;
  static const Color _darkInk = AppColors.textPrimary;
  static const Color _mutedText = Color(0xFF4B5563);
  static const Color _surfaceBg = Color(0xFFF6F8F7);
  static const Color _borderColor = AppColors.border;

  int? _openIndex = 0;

  static const List<(String, String)> _faqs = [
    (
      '01. هل استخدام تطبيق إسكان مجاني؟',
      'نعم، يمكنك تصفح العقارات ونشر الإعلانات واستخدام خدمات التطبيق مجانًا.',
    ),
    (
      '02. هل يمكنني تصفح العقارات دون إنشاء حساب؟',
      'نعم، ولكنك تحتاج إلى تسجيل الدخول وتفعيل حسابك للاستفادة من خدمات المفضلة والاستفسارات وطلب المعاينة.',
    ),
    (
      '03. ما المناطق التي يغطيها التطبيق؟',
      'يغطي التطبيق حاليًا محافظات قطاع غزة الخمس والمناطق التابعة لها.',
    ),
    (
      '04. كيف أضيف عقارًا للبيع أو الإيجار؟',
      'أنشئ حسابًا بصفتك مالك عقار، ثم اختر إضافة عقار، وأدخل البيانات المطلوبة وارفع الصور وأرسل الإعلان للمراجعة.',
    ),
    (
      '05. لماذا لا يظهر إعلاني بعد إضافته؟',
      'تخضع الإعلانات للمراجعة من إدارة التطبيق قبل نشرها. يمكنك متابعة حالة إعلانك من خلال قسم إعلاناتي.',
    ),
    (
      '06. كم عدد الإعلانات التي يمكنني نشرها؟',
      'يمكنك امتلاك خمسة إعلانات نشطة كحد أقصى في الوقت نفسه، بما فيها الإعلانات قيد المراجعة.',
    ),
    (
      '07. كم صورة يمكنني إضافة للعقار؟',
      'يمكنك إضافة خمس صور على الأقل وحتى 15 صورة لكل عقار.',
    ),
    (
      '08. هل يمكنني تعديل إعلاني بعد نشره؟',
      'نعم، يمكنك تعديل بيانات الإعلان وصوره، وسيعود الإعلان للمراجعة قبل نشره مجددًا.',
    ),
    (
      '09. كيف أتواصل مع مالك العقار؟',
      'يمكنك إرسال استفسار من صفحة تفاصيل العقار، وسيتمكن المالك من الرد عليك داخل التطبيق.',
    ),
    (
      '10. كيف أحجز موعدًا لمعاينة العقار؟',
      'اختر العقار المناسب، ثم اضغط على طلب المعاينة وحدد الموعد المقترح وانتظر رد المالك.',
    ),
    (
      '11. هل يمكنني إلغاء موعد المعاينة؟',
      'نعم، يمكن للمالك أو الباحث إلغاء الموعد قبل الوقت المحدد للمعاينة.',
    ),
    (
      '12. لماذا لا يظهر العنوان التفصيلي للعقار؟',
      'حفاظًا على خصوصية المالك، تظهر المحافظة والمنطقة فقط، ويصبح العنوان التفصيلي متاحًا بعد قبول طلب المعاينة.',
    ),
    (
      '13. كيف أحفظ عقارًا للرجوع إليه لاحقًا؟',
      'اضغط على أيقونة القلب بجانب العقار، وستجده في قسم المفضلة.',
    ),
    (
      '14. كيف أبلغ عن إعلان مخالف أو غير صحيح؟',
      'يمكنك استخدام خيار الإبلاغ من صفحة تفاصيل العقار وتحديد سبب البلاغ لتراجعه الإدارة.',
    ),
    (
      '15. ماذا أفعل إذا نسيت كلمة المرور؟',
      'اختر «نسيت كلمة المرور» من شاشة تسجيل الدخول، وأدخل بريدك الإلكتروني واتبع خطوات التحقق لتعيين كلمة مرور جديدة.',
    ),
    (
      '16. هل يضمن إسكان صحة العقارات المعروضة؟',
      'تراجع الإدارة الإعلانات قبل نشرها، وننصح بالتحقق من العقار ومستندات الملكية ومعاينته قبل إتمام أي اتفاق أو دفع أي مبلغ.',
    ),
  ];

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
          title: const Text('الأسئلة الشائعة'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _borderColor),
          ),
        ),
        body: ResponsiveContainer.reading(
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 18),
            itemCount: _faqs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final (question, answer) = _faqs[index];
              final isOpen = _openIndex == index;

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _openIndex = isOpen ? null : index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isOpen ? _primaryGreen : _borderColor,
                      width: isOpen ? 1.4 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              question,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isOpen ? _primaryGreen : _darkInk,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedRotation(
                            turns: isOpen ? 0.5 : 0,
                            duration: const Duration(milliseconds: 220),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: isOpen ? _primaryGreen : _mutedText,
                            ),
                          ),
                        ],
                      ),
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 220),
                        crossFadeState: isOpen
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            answer,
                            style: textTheme.bodyMedium?.copyWith(
                              color: _mutedText,
                              height: 1.65,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
