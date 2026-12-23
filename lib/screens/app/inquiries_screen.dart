import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/models/inquiry_model.dart';
import 'package:iskan_project/providers/inquiries_provider.dart';
import 'package:iskan_project/widgets/state_views.dart';

class InquiriesScreen extends StatefulWidget {
  const InquiriesScreen({super.key});

  @override
  State<InquiriesScreen> createState() => _InquiriesScreenState();
}

class _InquiriesScreenState extends State<InquiriesScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<InquiriesProvider>().loadInitial();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      context.read<InquiriesProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _answerDialog(InquiryModel inquiry) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final answer = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('الرد على الاستفسار'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inquiry.question,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'اكتب الإجابة',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v?.trim() ?? '').isEmpty ? 'أدخل الإجابة' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppBrand.green),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, controller.text.trim());
                }
              },
              child: const Text('إرسال الرد'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();
    if (answer == null || !mounted) return;

    final err = await context.read<InquiriesProvider>().answerInquiry(
          inquiryId: inquiry.id,
          answer: answer,
        );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'تم إرسال الرد بنجاح.'),
        backgroundColor: err == null ? AppBrand.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    final l = dt.toLocal();
    return '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final inquiries = context.watch<InquiriesProvider>();
    final isOwner = context.watch<AuthProvider>().user?.isOwner == true;

    if (inquiries.isLoading) {
      return const AppLoadingView(message: 'جاري تحميل الاستفسارات...');
    }

    if (inquiries.errorMessage != null && inquiries.items.isEmpty) {
      return AppErrorView(
        message: inquiries.errorMessage!,
        onRetry: () => inquiries.loadInitial(),
      );
    }

    if (inquiries.items.isEmpty) {
      return RefreshIndicator(
        color: AppBrand.green,
        onRefresh: () => inquiries.loadInitial(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            AppEmptyView(
              icon: Icons.question_answer_outlined,
              title: 'لا توجد استفسارات حالياً',
              subtitle: isOwner
                  ? 'ستظهر هنا استفسارات الباحثين عن عقاراتك.'
                  : 'يمكنك إرسال استفسار من داخل صفحة أي عقار.',
            ),
          ],
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: RefreshIndicator(
        color: AppBrand.green,
        onRefresh: () => inquiries.loadInitial(),
        child: ListView.builder(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: inquiries.items.length + (inquiries.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= inquiries.items.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(color: AppBrand.green),
                ),
              );
            }

            final item = inquiries.items[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.listingTitle?.isNotEmpty == true
                                ? item.listingTitle!
                                : 'استفسار على عقار',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          _formatDate(item.createdAt),
                          style: const TextStyle(
                            color: Colors.black45,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.question,
                      style: const TextStyle(fontSize: 14.5, height: 1.4),
                    ),
                    const SizedBox(height: 10),
                    if (item.isAnswered)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppBrand.greenLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الإجابة:',
                              style: TextStyle(
                                color: AppBrand.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.answer!,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    else if (isOwner)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppBrand.green,
                          ),
                          onPressed: inquiries.isSubmitting
                              ? null
                              : () => _answerDialog(item),
                          icon: const Icon(Icons.reply, size: 18),
                          label: const Text('الرد'),
                        ),
                      )
                    else
                      const Text(
                        'بانتظار رد المالك',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
