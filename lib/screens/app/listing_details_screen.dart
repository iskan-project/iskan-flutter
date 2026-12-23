import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/core/network/api_error_mapper.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/providers/favorites_provider.dart';
import 'package:iskan_project/providers/inquiries_provider.dart';
import 'package:iskan_project/providers/listings_provider.dart';
import 'package:iskan_project/widgets/state_views.dart';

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
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      _showSnack('يرجى تسجيل الدخول لإرسال استفسار.', Colors.orange);
      return;
    }

    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final submitted = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إرسال استفسار للمالك'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              maxLines: 4,
              maxLength: 1000,
              decoration: const InputDecoration(
                hintText: 'اكتب سؤالك حول هذا العقار...',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if ((v?.trim() ?? '').isEmpty) {
                  return 'يرجى كتابة نص الاستفسار';
                }
                return null;
              },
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
              child: const Text('إرسال'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();
    if (submitted == null || !mounted) return;

    final err = await context.read<InquiriesProvider>().askQuestion(
          listingId: widget.listingId,
          question: submitted,
        );
    if (!mounted) return;

    if (err == null) {
      _showSnack('تم إرسال استفسارك بنجاح.', AppBrand.green);
    } else {
      _showSnack(err, Colors.red);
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

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'تفاصيل العقار',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildGallery(listing),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        _Tag(
                                          text: ListingModel.listingTypeLabel(
                                            listing.listingType,
                                          ),
                                          bg: AppBrand.green,
                                          fg: Colors.white,
                                        ),
                                        _Tag(
                                          text: ListingModel.propertyTypeLabel(
                                            listing.propertyType,
                                          ),
                                          bg: AppBrand.greenLight,
                                          fg: AppBrand.green,
                                        ),
                                        _Tag(
                                          text: ListingModel.statusLabel(
                                            listing.status,
                                          ),
                                          bg: Colors.grey.shade200,
                                          fg: Colors.black87,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      listing.title,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      listing.formattedPrice,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppBrand.green,
                                      ),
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
                                          child: Text(
                                            listing.locationText,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 28),
                                    const Text(
                                      'المواصفات',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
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
                                          value: ListingModel.currencyLabel(
                                            listing.currency,
                                          ),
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
                                            value: ListingModel.conditionLabel(
                                              listing.condition,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const Divider(height: 28),
                                    const Text(
                                      'الوصف',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      listing.description,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        height: 1.6,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    if (listing.detailedAddress != null &&
                                        listing.detailedAddress!.isNotEmpty) ...[
                                      const Divider(height: 28),
                                      const Text(
                                        'العنوان التفصيلي',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        listing.detailedAddress!,
                                        style: const TextStyle(fontSize: 15),
                                      ),
                                    ],
                                    const Divider(height: 28),
                                    _DateRow(
                                      label: 'تاريخ الإضافة',
                                      value: _formatDate(listing.createdAt),
                                    ),
                                    const SizedBox(height: 4),
                                    _DateRow(
                                      label: 'آخر تحديث',
                                      value: _formatDate(listing.updatedAt),
                                    ),
                                    const SizedBox(height: 80),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
        bottomNavigationBar: listing == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppBrand.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed:
                          inquiries.isSubmitting ? null : _openInquiryDialog,
                      icon: const Icon(Icons.question_answer_outlined),
                      label: Text(
                        inquiries.isSubmitting
                            ? 'جاري الإرسال...'
                            : 'إرسال استفسار',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildGallery(ListingModel listing) {
    if (listing.images.isEmpty) {
      return Container(
        height: 220,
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
      height: 250,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: listing.images.length,
            onPageChanged: (i) => setState(() => _imageIndex = i),
            itemBuilder: (_, index) {
              return CachedNetworkImage(
                imageUrl: listing.images[index].url,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, _) => Container(
                  color: Colors.grey.shade200,
                  child: const Center(
                    child: CircularProgressIndicator(color: AppBrand.green),
                  ),
                ),
                errorWidget: (_, _, _) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.broken_image_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                ),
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
      width: 110,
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
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: Colors.black54),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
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
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.black54, fontSize: 13),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ],
    );
  }
}
