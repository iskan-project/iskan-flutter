import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/providers/admin_listings_provider.dart';
import 'package:iskan_project/screens/app/listing_details_screen.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/widgets/listing_card.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';
import 'package:iskan_project/widgets/state_views.dart';
import 'package:iskan_project/widgets/text_input_dialog.dart';

class AdminReviewScreen extends StatefulWidget {
  const AdminReviewScreen({super.key});

  @override
  State<AdminReviewScreen> createState() => _AdminReviewScreenState();
}

class _AdminReviewScreenState extends State<AdminReviewScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminListingsProvider>().loadPending();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      context.read<AdminListingsProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _rejectDialog(ListingModel listing) async {
    final provider = context.read<AdminListingsProvider>();
    if (provider.isSubmitting) return;
    final messenger = ScaffoldMessenger.of(context);

    final reason = await showTextInputDialog(
      context: context,
      title: 'رفض الإعلان',
      labelText: 'سبب الرفض',
      confirmLabel: 'تأكيد الرفض',
      confirmColor: Colors.red,
      maxLines: 3,
      maxLength: 1000,
      emptyErrorText: 'أدخل سبب الرفض',
    );
    if (reason == null || reason.isEmpty || !mounted) return;

    final ok = await provider.reject(listing.id, reason);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'تم رفض الإعلان.' : (provider.actionError ?? 'تعذر رفض الإعلان.'),
        ),
        backgroundColor: ok ? AppBrand.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _bulkApprove() async {
    final provider = context.read<AdminListingsProvider>();
    final ids = provider.pending.take(50).map((e) => e.id).toList();
    if (ids.isEmpty) return;

    final results = await provider.bulkApprove(ids);
    if (!mounted) return;
    if (results == null) {
      _showSnack(provider.actionError ?? 'تعذر اعتماد الإعلانات.', Colors.red);
      return;
    }
    final approvedCount = results.where((r) => r.approved).length;
    _showSnack(
      'تم اعتماد $approvedCount من أصل ${results.length} إعلان.',
      AppBrand.green,
    );
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminListingsProvider>();

    if (provider.isLoading) {
      return const AppLoadingView(message: 'جاري تحميل الإعلانات المعلقة...');
    }

    if (provider.errorMessage != null && provider.pending.isEmpty) {
      return AppErrorView(
        message: provider.errorMessage!,
        onRetry: () => provider.loadPending(),
      );
    }

    if (provider.pending.isEmpty) {
      return RefreshIndicator(
        color: AppBrand.green,
        onRefresh: () => provider.loadPending(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 80),
            AppEmptyView(
              icon: Icons.verified_outlined,
              title: 'لا توجد إعلانات بانتظار المراجعة',
              subtitle: 'كل الإعلانات تمت مراجعتها.',
            ),
          ],
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ResponsiveContainer(
        maxWidth: AppBreakpoints.contentMaxWidth,
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'بانتظار المراجعة (${provider.pending.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: provider.isSubmitting ? null : _bulkApprove,
                  icon: const Icon(Icons.done_all, size: 18),
                  label: const Text('اعتماد الكل'),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppBrand.green,
              onRefresh: () => provider.loadPending(),
              child: ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: provider.pending.length + (provider.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= provider.pending.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: CircularProgressIndicator(color: AppBrand.green),
                      ),
                    );
                  }

                  final item = provider.pending[index];
                  return ListingCard(
                    listing: item,
                    showStatusBadge: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ListingDetailsScreen(
                            listingId: item.id,
                            initialListing: item,
                          ),
                        ),
                      );
                    },
                    footer: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppBrand.green,
                          ),
                          onPressed: provider.isSubmitting
                              ? null
                              : () async {
                                  final ok = await provider.approve(item.id);
                                  if (!mounted) return;
                                  _showSnack(
                                    ok
                                        ? 'تم اعتماد الإعلان ونشره.'
                                        : (provider.actionError ??
                                            'تعذر اعتماد الإعلان.'),
                                    ok ? AppBrand.green : Colors.red,
                                  );
                                },
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('اعتماد'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          onPressed: provider.isSubmitting
                              ? null
                              : () => _rejectDialog(item),
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text('رفض'),
                        ),
                        OutlinedButton.icon(
                          onPressed: provider.isSubmitting
                              ? null
                              : () async {
                                  final ok = await provider.hide(item.id);
                                  if (!mounted) return;
                                  _showSnack(
                                    ok
                                        ? 'تم إخفاء الإعلان.'
                                        : (provider.actionError ??
                                            'تعذر إخفاء الإعلان.'),
                                    ok ? AppBrand.green : Colors.red,
                                  );
                                },
                          icon: const Icon(
                            Icons.visibility_off_outlined,
                            size: 18,
                          ),
                          label: const Text('إخفاء'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
