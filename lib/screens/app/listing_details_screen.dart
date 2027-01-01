import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/network/api_error_mapper.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/core/utils/image_urls.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/providers/favorites_provider.dart';
import 'package:iskan_project/providers/inquiries_provider.dart';
import 'package:iskan_project/providers/listings_provider.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';
import 'package:iskan_project/widgets/state_views.dart';
import 'package:iskan_project/widgets/text_input_dialog.dart';

class ListingDetailsScreen extends StatefulWidget {
  final String listingId;
  final ListingModel? initialListing;

  const ListingDetailsScreen({
    super.key,
    required this.listingId,
    this.initialListing,
  });

  @override
  State<ListingDetailsScreen> createState() => _ListingDetailsScreenState();
}

class _ListingDetailsScreenState extends State<ListingDetailsScreen> {
  ListingModel? _listing;
  bool _isLoading = true;
  bool _isInquiryDialogOpen = false;
  String? _errorMessage;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _listing = widget.initialListing;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _isLoading = _listing == null;
      _errorMessage = null;
    });

    try {
      final fetched =
          await context.read<ListingsProvider>().fetchDetails(widget.listingId);
      if (!mounted) return;
      setState(() {
        _listing = fetched;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_listing == null) {
          _errorMessage = ApiErrorMapper.map(e);
        }
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final listing = _listing;
    if (listing == null) return;

    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      _showSnack('يرجى تسجيل الدخول لإضافة العقار إلى المفضلة.', Colors.orange);
      return;
    }

    final err = await context.read<FavoritesProvider>().toggleFavorite(listing);
    if (!mounted) return;
    if (err != null) {
      _showSnack(err, Colors.red);
    }
  }

  Future<void> _openInquiryDialog() async {
    if (_isInquiryDialogOpen) return;

    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      _showSnack('يرجى تسجيل الدخول لإرسال استفسار.', Colors.orange);
      return;
    }

    final inquiriesProvider = context.read<InquiriesProvider>();
    if (inquiriesProvider.isSubmitting) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isInquiryDialogOpen = true);

    String? submitted;
    try {
      submitted = await showTextInputDialog(
        context: context,
        title: 'إرسال استفسار للمالك',
        hintText: 'اكتب سؤالك حول هذا العقار...',
        confirmLabel: 'إرسال',
        confirmColor: AppBrand.green,
        maxLines: 4,
        maxLength: 1000,
        emptyErrorText: 'يرجى كتابة نص الاستفسار',
      );
    } finally {
      if (mounted) setState(() => _isInquiryDialogOpen = false);
    }

    if (submitted == null || submitted.isEmpty || !mounted) return;

    try {
      final err = await inquiriesProvider.askQuestion(
        listingId: widget.listingId,
        question: submitted,
      );
      if (!mounted) return;

      if (err == null) {
        _showSnackWithMessenger(
          messenger,
          'تم إرسال استفسارك بنجاح.',
          AppBrand.green,
        );
      } else {
        _showSnackWithMessenger(messenger, err, Colors.red);
      }
    } catch (_) {
      if (!mounted) return;
      _showSnackWithMessenger(
        messenger,
        'تعذر إرسال الاستفسار حالياً، يرجى المحاولة مرة أخرى.',
        Colors.red,
      );
    }
  }

  void _showSnack(String message, Color color) {
    if (!mounted) return;
    _showSnackWithMessenger(ScaffoldMessenger.of(context), message, color);
  }

  void _showSnackWithMessenger(
    ScaffoldMessengerState messenger,
    String message,
    Color color,
  ) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'غير متوفر';
    final l = dt.toLocal();
    return '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final inquiries = context.watch<InquiriesProvider>();
    final listing = _listing;
    final isFav = listing != null && favorites.isFavorite(listing.id);
    final isFavBusy = listing != null && favorites.isToggling(listing.id);
    final isDesktop = context.isDesktop;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            isDesktop ? const Color(0xFFF6F8F7) : AppColors.background,
        appBar: AppBar(
          title: const Text('تفاصيل العقار'),
          actions: [
            if (listing != null)
              IconButton(
                onPressed: isFavBusy ? null : _toggleFavorite,
                icon: isFavBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppBrand.green,
                        ),
                      )
                    : Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : Colors.black54,
                      ),
              ),
          ],
        ),
        body: _isLoading
            ? const AppLoadingView(message: 'جاري تحميل تفاصيل العقار...')
            : _errorMessage != null && listing == null
                ? AppErrorView(message: _errorMessage!, onRetry: _loadDetails)
                : listing == null
                    ? const AppEmptyView(
                        icon: Icons.home_outlined,
                        title: 'العقار غير موجود',
                      )
                    : RefreshIndicator(
                        color: AppBrand.green,
                        onRefresh: _loadDetails,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ResponsiveContainer(
                            maxWidth: AppBreakpoints.contentMaxWidth,
                            padding: isDesktop
                                ? const EdgeInsets.all(24)
                                : EdgeInsets.zero,
                            child: isDesktop
                                ? _buildDesktopBody(listing, inquiries)
                                : _buildMobileBody(listing),
                          ),
                        ),
                      ),
        bottomNavigationBar: (listing == null || isDesktop)
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      onPressed:
                          (inquiries.isSubmitting || _isInquiryDialogOpen)
                              ? null
                              : _openInquiryDialog,
                      icon: const Icon(Icons.question_answer_outlined),
                      label: Text(
                        inquiries.isSubmitting
                            ? 'جاري الإرسال...'
                            : 'إرسال استفسار',
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildDesktopBody(ListingModel listing, InquiriesProvider inquiries) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: _buildGallery(listing, height: 420),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInfoContent(listing),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: (inquiries.isSubmitting || _isInquiryDialogOpen)
                        ? null
                        : _openInquiryDialog,
                    icon: const Icon(Icons.question_answer_outlined),
                    label: Text(
                      inquiries.isSubmitting
                          ? 'جاري الإرسال...'
                          : 'إرسال استفسار للمالك',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileBody(ListingModel listing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildGallery(listing, height: 250),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoContent(listing),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoContent(ListingModel listing) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _Tag(
              text: ListingModel.listingTypeLabel(listing.listingType),
              bg: AppBrand.green,
              fg: Colors.white,
            ),
            _Tag(
              text: ListingModel.propertyTypeLabel(listing.propertyType),
              bg: AppBrand.greenLight,
              fg: AppBrand.green,
            ),
            _Tag(
              text: ListingModel.statusLabel(listing.status),
              bg: Colors.grey.shade200,
              fg: Colors.black87,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(listing.title, style: textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          listing.formattedPrice,
          style: textTheme.headlineSmall?.copyWith(color: AppBrand.green),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: AppBrand.green,
              size: 20,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(listing.locationText, style: textTheme.bodyLarge),
            ),
          ],
        ),
        const Divider(height: 28),
        Text('المواصفات', style: textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _SpecTile(
              icon: Icons.square_foot,
              label: 'المساحة',
              value: listing.formattedArea,
            ),
            _SpecTile(
              icon: Icons.monetization_on_outlined,
              label: 'العملة',
              value: ListingModel.currencyLabel(listing.currency),
            ),
            if (listing.rooms != null)
              _SpecTile(
                icon: Icons.bed_outlined,
                label: 'الغرف',
                value: '${listing.rooms}',
              ),
            if (listing.bathrooms != null)
              _SpecTile(
                icon: Icons.bathtub_outlined,
                label: 'الحمامات',
                value: '${listing.bathrooms}',
              ),
            if (listing.floor != null)
              _SpecTile(
                icon: Icons.layers_outlined,
                label: 'الطابق',
                value: '${listing.floor}',
              ),
            if (listing.condition != null)
              _SpecTile(
                icon: Icons.fact_check_outlined,
                label: 'الحالة',
                value: ListingModel.conditionLabel(listing.condition),
              ),
          ],
        ),
        const Divider(height: 28),
        Text('الوصف', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(listing.description, style: textTheme.bodyLarge),
        if (listing.detailedAddress != null &&
            listing.detailedAddress!.isNotEmpty) ...[
          const Divider(height: 28),
          Text('العنوان التفصيلي', style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(listing.detailedAddress!, style: textTheme.bodyLarge),
        ],
        const Divider(height: 28),
        _DateRow(label: 'تاريخ الإضافة', value: _formatDate(listing.createdAt)),
        const SizedBox(height: 4),
        _DateRow(label: 'آخر تحديث', value: _formatDate(listing.updatedAt)),
      ],
    );
  }

  Widget _buildGallery(ListingModel listing, {required double height}) {
    if (listing.images.isEmpty) {
      return Container(
        height: height,
        color: AppBrand.greenLight,
        child: const Center(
          child: Icon(
            Icons.home_work_outlined,
            size: 72,
            color: AppBrand.green,
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: listing.images.length,
            onPageChanged: (i) => setState(() => _imageIndex = i),
            itemBuilder: (_, index) {
              final resolvedUrl = iskanImageUrl(
                listing.images[index].url,
                width: 1200,
              );
              final placeholder = Container(
                color: Colors.grey.shade200,
                child: const Center(
                  child: CircularProgressIndicator(color: AppBrand.green),
                ),
              );
              final errorFallback = Container(
                color: Colors.grey.shade200,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.broken_image_outlined,
                  size: 48,
                  color: Colors.grey,
                ),
              );

              if (kIsWeb) {
                return Image.network(
                  resolvedUrl,
                  key: ValueKey(resolvedUrl),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  gaplessPlayback: true,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return placeholder;
                  },
                  errorBuilder: (context, error, stackTrace) => errorFallback,
                );
              }

              return CachedNetworkImage(
                key: ValueKey(resolvedUrl),
                imageUrl: resolvedUrl,
                memCacheWidth: 1200,
                fadeInDuration: const Duration(milliseconds: 150),
                fadeOutDuration: const Duration(milliseconds: 100),
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, _) => placeholder,
                errorWidget: (_, _, _) => errorFallback,
              );
            },
          ),
          if (listing.images.length > 1)
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  listing.images.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _imageIndex == i ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _imageIndex == i
                          ? AppBrand.green
                          : Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _Tag({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SpecTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppBrand.green, size: 22),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final String value;

  const _DateRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('$label: ', style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
