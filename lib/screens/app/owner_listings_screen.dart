import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/providers/owner_listings_provider.dart';
import 'package:iskan_project/screens/app/listing_details_screen.dart';
import 'package:iskan_project/screens/app/owner_listing_form_screen.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/widgets/listing_card.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';
import 'package:iskan_project/widgets/state_views.dart';

class OwnerListingsScreen extends StatefulWidget {
  const OwnerListingsScreen({super.key});

  @override
  State<OwnerListingsScreen> createState() => _OwnerListingsScreenState();
}

class _OwnerListingsScreenState extends State<OwnerListingsScreen> {
  final _scrollController = ScrollController();

  static const _statuses = <String?>[
    null,
    'DRAFT',
    'PENDING_REVIEW',
    'PUBLISHED',
    'REJECTED',
    'SOLD',
    'RENTED',
    'CLOSED',
    'HIDDEN',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OwnerListingsProvider>().loadInitial();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      context.read<OwnerListingsProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openForm([ListingModel? existing]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OwnerListingFormScreen(existing: existing),
      ),
    );
    if (changed == true && mounted) {
      final p = context.read<OwnerListingsProvider>();
      await p.loadInitial(status: p.statusFilter);
    }
  }

  Future<void> _confirmAndDelete(ListingModel listing) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف الإعلان'),
          content: Text('هل تريد حذف "${listing.title}"؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;

    final provider = context.read<OwnerListingsProvider>();
    final deleted = await provider.deleteListing(listing.id);
    if (!mounted) return;
    _showSnack(
      deleted ? 'تم حذف الإعلان.' : (provider.actionError ?? 'تعذر حذف الإعلان.'),
      deleted ? AppBrand.green : Colors.red,
    );
  }

  Future<void> _runAction(
    Future<ListingModel?> Function() action,
    String successMessage,
  ) async {
    final provider = context.read<OwnerListingsProvider>();
    final result = await action();
    if (!mounted) return;
    if (result != null) {
      _showSnack(successMessage, AppBrand.green);
    } else {
      _showSnack(provider.actionError ?? 'تعذر تنفيذ الإجراء.', Colors.red);
    }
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
    final provider = context.watch<OwnerListingsProvider>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppBrand.green,
          foregroundColor: Colors.white,
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('إضافة عقار'),
        ),
        body: ResponsiveContainer(
          maxWidth: AppBreakpoints.contentMaxWidth,
          child: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _statuses.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final status = _statuses[idx];
                  final selected = provider.statusFilter == status;
                  final label = status == null
                      ? 'الكل'
                      : ListingModel.statusLabel(status);
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    selectedColor: AppBrand.greenLight,
                    onSelected: (_) => provider.loadInitial(status: status),
                  );
                },
              ),
            ),
            Expanded(
              child: _buildList(provider),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildList(OwnerListingsProvider provider) {
    if (provider.isLoading) {
      return const AppLoadingView(message: 'جاري تحميل إعلاناتك...');
    }

    if (provider.errorMessage != null && provider.items.isEmpty) {
      return AppErrorView(
        message: provider.errorMessage!,
        onRetry: () => provider.loadInitial(status: provider.statusFilter),
      );
    }

    if (provider.items.isEmpty) {
      return RefreshIndicator(
        color: AppBrand.green,
        onRefresh: () => provider.loadInitial(status: provider.statusFilter),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            AppEmptyView(
              icon: Icons.real_estate_agent_outlined,
              title: 'لا توجد إعلانات بعد',
              subtitle: 'ابدأ بإضافة أول عقار لك لعرضه على الباحثين عن سكن.',
              action: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppBrand.green),
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('إضافة عقار'),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppBrand.green,
      onRefresh: () => provider.loadInitial(status: provider.statusFilter),
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        itemCount: provider.items.length + (provider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= provider.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppBrand.green),
              ),
            );
          }

          final item = provider.items[index];
          final st = item.status.toUpperCase();
          final canSubmit = st == 'DRAFT' || st == 'REJECTED';
          final canClose = st == 'PUBLISHED';
          final canMarkSold = st == 'PUBLISHED' && item.listingType == 'SALE';
          final canMarkRented =
              st == 'PUBLISHED' && item.listingType == 'RENT';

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
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (item.rejectionReason != null &&
                    item.rejectionReason!.trim().isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      'سبب الرفض: ${item.rejectionReason}',
                      style: TextStyle(color: Colors.red.shade800, fontSize: 12.5),
                    ),
                  ),
                ],
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    OutlinedButton.icon(
                      onPressed:
                          provider.isSubmitting ? null : () => _openForm(item),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('تعديل'),
                    ),
                    if (canSubmit)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppBrand.green,
                        ),
                        onPressed: provider.isSubmitting
                            ? null
                            : () => _runAction(
                                  () => provider.submitForReview(item.id),
                                  'تم إرسال الإعلان للمراجعة.',
                                ),
                        icon: const Icon(Icons.send_outlined, size: 17),
                        label: const Text('إرسال للمراجعة'),
                      ),
                    if (canMarkSold)
                      OutlinedButton(
                        onPressed: provider.isSubmitting
                            ? null
                            : () => _runAction(
                                  () => provider.markSold(item.id),
                                  'تم تحديث حالة العقار إلى: تم البيع.',
                                ),
                        child: const Text('تم البيع'),
                      ),
                    if (canMarkRented)
                      OutlinedButton(
                        onPressed: provider.isSubmitting
                            ? null
                            : () => _runAction(
                                  () => provider.markRented(item.id),
                                  'تم تحديث حالة العقار إلى: تم التأجير.',
                                ),
                        child: const Text('تم التأجير'),
                      ),
                    if (canClose)
                      OutlinedButton(
                        onPressed: provider.isSubmitting
                            ? null
                            : () => _runAction(
                                  () => provider.closeListing(item.id),
                                  'تم إغلاق الإعلان.',
                                ),
                        child: const Text('إغلاق'),
                      ),
                    IconButton(
                      onPressed: provider.isSubmitting
                          ? null
                          : () => _confirmAndDelete(item),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      tooltip: 'حذف',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
