import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/providers/favorites_provider.dart';
import 'package:iskan_project/providers/listings_provider.dart';
import 'package:iskan_project/providers/locations_provider.dart';
import 'package:iskan_project/screens/app/listing_details_screen.dart';
import 'package:iskan_project/widgets/listing_card.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';
import 'package:iskan_project/widgets/state_views.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final listings = context.read<ListingsProvider>();
      if (listings.items.isEmpty && !listings.isLoading) {
        listings.loadInitial();
      }
      context.read<LocationsProvider>().loadGovernorates();

      final auth = context.read<AuthProvider>();
      final favorites = context.read<FavoritesProvider>();
      if (auth.isAuthenticated && !favorites.initialized) {
        favorites.loadFavorites(silent: true);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      context.read<ListingsProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openFilterSheet() async {
    final listingsProvider = context.read<ListingsProvider>();
    final result = await showModalBottomSheet<ListingFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ListingsFilterSheet(initial: listingsProvider.filters),
    );
    if (result != null && mounted) {
      await listingsProvider.applyFilters(result);
    }
  }

  Future<void> _toggleFavorite(ListingModel listing) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى تسجيل الدخول لإضافة العقار إلى المفضلة.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final err = await context.read<FavoritesProvider>().toggleFavorite(listing);
    if (!mounted || err == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listings = context.watch<ListingsProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final filters = listings.filters;
    final hPad = context.horizontalPadding;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ResponsiveContainer(
        maxWidth: AppBreakpoints.wideContentMaxWidth,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (value) => listings.updateSearch(value),
                      decoration: InputDecoration(
                        hintText: 'ابحث عن عقار...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                  listings.updateSearch('');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Badge(
                    isLabelVisible: filters.activeFilterCount > 0,
                    label: Text('${filters.activeFilterCount}'),
                    backgroundColor: AppBrand.green,
                    child: IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: AppBrand.greenLight,
                        foregroundColor: AppBrand.green,
                        padding: const EdgeInsets.all(12),
                      ),
                      onPressed: _openFilterSheet,
                      icon: const Icon(Icons.tune),
                      tooltip: 'تصفية وترتيب',
                    ),
                  ),
                ],
              ),
            ),
            if (filters.hasActiveFilters)
              Padding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (filters.listingType != null)
                              _ActiveChip(
                                label: ListingModel.listingTypeLabel(
                                  filters.listingType!,
                                ),
                              ),
                            if (filters.propertyType != null)
                              _ActiveChip(
                                label: ListingModel.propertyTypeLabel(
                                  filters.propertyType!,
                                ),
                              ),
                            if (filters.currency != null)
                              _ActiveChip(
                                label: ListingModel.currencyLabel(
                                  filters.currency!,
                                ),
                              ),
                            if (filters.sort != 'NEWEST')
                              _ActiveChip(
                                label: ListingModel.sortLabel(filters.sort),
                              ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        listings.clearFilters();
                      },
                      child: const Text(
                        'مسح الكل',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _buildBody(listings, favorites, hPad),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    ListingsProvider listings,
    FavoritesProvider favorites,
    double hPad,
  ) {
    if (listings.isLoading) {
      return const AppLoadingView(message: 'جاري تحميل العقارات...');
    }

    if (listings.errorMessage != null && listings.items.isEmpty) {
      return AppErrorView(
        message: listings.errorMessage!,
        onRetry: () => listings.loadInitial(),
      );
    }

    if (listings.items.isEmpty) {
      return RefreshIndicator(
        color: AppBrand.green,
        onRefresh: () => listings.loadInitial(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            AppEmptyView(
              icon: Icons.home_work_outlined,
              title: 'لا توجد عقارات مطابقة حالياً',
              subtitle: listings.filters.hasActiveFilters
                  ? 'جرّب تعديل الفلاتر أو البحث بكلمة أخرى.'
                  : 'سيظهر هنا أحدث العقارات المنشورة فور توفرها.',
              action: listings.filters.hasActiveFilters
                  ? OutlinedButton(
                      onPressed: () {
                        _searchController.clear();
                        listings.clearFilters();
                      },
                      child: const Text('إعادة ضبط الفلاتر'),
                    )
                  : null,
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = AppBreakpoints.listingColumnsForWidth(constraints.maxWidth);
        return RefreshIndicator(
          color: AppBrand.green,
          onRefresh: () => listings.loadInitial(),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
                sliver: cols == 1
                    ? SliverList.builder(
                        itemCount: listings.items.length,
                        itemBuilder: (context, index) => _buildCard(
                          listings.items[index],
                          favorites,
                        ),
                      )
                    : SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 348,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildCard(
                            listings.items[index],
                            favorites,
                            bottomMargin: 0,
                          ),
                          childCount: listings.items.length,
                        ),
                      ),
              ),
              if (listings.hasMore)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: listings.loadMoreError != null
                        ? Column(
                            children: [
                              Text(
                                listings.loadMoreError!,
                                style: const TextStyle(color: Colors.red),
                              ),
                              TextButton(
                                onPressed: () => listings.loadMore(),
                                child: const Text('إعادة المحاولة'),
                              ),
                            ],
                          )
                        : const Center(
                            child: CircularProgressIndicator(
                              color: AppBrand.green,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(
    ListingModel item,
    FavoritesProvider favorites, {
    double bottomMargin = 14,
  }) {
    return ListingCard(
      listing: item,
      bottomMargin: bottomMargin,
      isFavorite: favorites.isFavorite(item.id),
      isFavoriteBusy: favorites.isToggling(item.id),
      onFavoriteTap: () => _toggleFavorite(item),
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
    );
  }
}

class _ActiveChip extends StatelessWidget {
  final String label;

  const _ActiveChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(end: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppBrand.greenLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppBrand.green,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _ListingsFilterSheet extends StatefulWidget {
  final ListingFilters initial;

  const _ListingsFilterSheet({required this.initial});

  @override
  State<_ListingsFilterSheet> createState() => _ListingsFilterSheetState();
}

class _ListingsFilterSheetState extends State<_ListingsFilterSheet> {
  String? _governorateId;
  String? _areaId;
  String? _propertyType;
  String? _listingType;
  String? _currency;
  late String _sort;

  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;
  late final TextEditingController _minAreaController;
  late final TextEditingController _maxAreaController;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _governorateId = i.governorateId;
    _areaId = i.areaId;
    _propertyType = i.propertyType;
    _listingType = i.listingType;
    _currency = i.currency;
    _sort = i.sort;
    _minPriceController =
        TextEditingController(text: i.minPrice?.toString() ?? '');
    _maxPriceController =
        TextEditingController(text: i.maxPrice?.toString() ?? '');
    _minAreaController =
        TextEditingController(text: i.minArea?.toString() ?? '');
    _maxAreaController =
        TextEditingController(text: i.maxArea?.toString() ?? '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final loc = context.read<LocationsProvider>();
      loc.loadGovernorates();
      if (_governorateId != null) {
        loc.loadAreas(_governorateId!);
      }
    });
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minAreaController.dispose();
    _maxAreaController.dispose();
    super.dispose();
  }

  num? _parseNum(String text) {
    final v = num.tryParse(text.trim());
    if (v == null || v < 0) return null;
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationsProvider>();
    final areas = loc.areasFor(_governorateId);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'تصفية وترتيب العقارات',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _governorateId = null;
                        _areaId = null;
                        _propertyType = null;
                        _listingType = null;
                        _currency = null;
                        _sort = 'NEWEST';
                        _minPriceController.clear();
                        _maxPriceController.clear();
                        _minAreaController.clear();
                        _maxAreaController.clear();
                      });
                    },
                    child: const Text('إعادة ضبط'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _governorateId,
                decoration: const InputDecoration(labelText: 'المحافظة'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('الكل'),
                  ),
                  ...loc.governorates.map(
                    (g) => DropdownMenuItem<String?>(
                      value: g.id,
                      child: Text(g.nameAr),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _governorateId = value;
                    _areaId = null;
                  });
                  if (value != null) {
                    context.read<LocationsProvider>().loadAreas(value);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue:
                    areas.any((a) => a.id == _areaId) ? _areaId : null,
                decoration: InputDecoration(
                  labelText: loc.isLoadingAreas(_governorateId)
                      ? 'جاري تحميل المناطق...'
                      : 'المنطقة',
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('الكل'),
                  ),
                  ...areas.map(
                    (a) => DropdownMenuItem<String?>(
                      value: a.id,
                      child: Text(a.nameAr),
                    ),
                  ),
                ],
                onChanged: _governorateId == null
                    ? null
                    : (value) => setState(() => _areaId = value),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _listingType,
                      decoration: const InputDecoration(labelText: 'نوع العرض'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('الكل')),
                        DropdownMenuItem(value: 'SALE', child: Text('للبيع')),
                        DropdownMenuItem(value: 'RENT', child: Text('للإيجار')),
                      ],
                      onChanged: (v) => setState(() => _listingType = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _propertyType,
                      decoration: const InputDecoration(labelText: 'نوع العقار'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('الكل')),
                        DropdownMenuItem(
                            value: 'APARTMENT', child: Text('شقة')),
                        DropdownMenuItem(value: 'HOUSE', child: Text('منزل')),
                        DropdownMenuItem(value: 'LAND', child: Text('أرض')),
                      ],
                      onChanged: (v) => setState(() => _propertyType = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _currency,
                      decoration: const InputDecoration(labelText: 'العملة'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('الكل')),
                        DropdownMenuItem(value: 'ILS', child: Text('شيكل')),
                        DropdownMenuItem(value: 'USD', child: Text('دولار')),
                      ],
                      onChanged: (v) => setState(() => _currency = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _sort,
                      decoration: const InputDecoration(labelText: 'الترتيب'),
                      items: const [
                        DropdownMenuItem(
                            value: 'NEWEST', child: Text('الأحدث')),
                        DropdownMenuItem(
                            value: 'PRICE_ASC', child: Text('الأقل سعراً')),
                        DropdownMenuItem(
                            value: 'PRICE_DESC', child: Text('الأعلى سعراً')),
                        DropdownMenuItem(
                            value: 'AREA_ASC', child: Text('الأصغر مساحة')),
                        DropdownMenuItem(
                            value: 'AREA_DESC', child: Text('الأكبر مساحة')),
                      ],
                      onChanged: (v) => setState(() => _sort = v ?? 'NEWEST'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minPriceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'أقل سعر'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _maxPriceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'أعلى سعر'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minAreaController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(labelText: 'أقل مساحة (م²)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _maxAreaController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(labelText: 'أعلى مساحة (م²)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    final filters = ListingFilters(
                      q: widget.initial.q,
                      governorateId: _governorateId,
                      areaId: _areaId,
                      propertyType: _propertyType,
                      listingType: _listingType,
                      currency: _currency,
                      minPrice: _parseNum(_minPriceController.text),
                      maxPrice: _parseNum(_maxPriceController.text),
                      minArea: _parseNum(_minAreaController.text),
                      maxArea: _parseNum(_maxAreaController.text),
                      sort: _sort,
                    );
                    Navigator.pop(context, filters);
                  },
                  child: const Text('تطبيق الفلاتر'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
