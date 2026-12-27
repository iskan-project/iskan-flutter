import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/providers/favorites_provider.dart';
import 'package:iskan_project/screens/app/listing_details_screen.dart';
import 'package:iskan_project/widgets/listing_card.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';
import 'package:iskan_project/widgets/state_views.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FavoritesProvider>().loadFavorites();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      context.read<FavoritesProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _toggle(ListingModel listing) async {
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
    final favorites = context.watch<FavoritesProvider>();

    if (favorites.isLoading) {
      return const AppLoadingView(message: 'جاري تحميل المفضلة...');
    }

    if (favorites.errorMessage != null && favorites.items.isEmpty) {
      return AppErrorView(
        message: favorites.errorMessage!,
        onRetry: () => favorites.loadFavorites(),
      );
    }

    if (favorites.items.isEmpty) {
      return RefreshIndicator(
        color: AppBrand.green,
        onRefresh: () => favorites.loadFavorites(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 80),
            AppEmptyView(
              icon: Icons.favorite_border,
              title: 'قائمة المفضلة فارغة',
              subtitle: 'اضغط على أيقونة القلب لحفظ العقارات التي تعجبك.',
            ),
          ],
        ),
      );
    }

    final hPad = context.horizontalPadding;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ResponsiveContainer(
        maxWidth: AppBreakpoints.wideContentMaxWidth,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cols =
                AppBreakpoints.listingColumnsForWidth(constraints.maxWidth);
            return RefreshIndicator(
              color: AppBrand.green,
              onRefresh: () => favorites.loadFavorites(),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.all(hPad),
                    sliver: cols == 1
                        ? SliverList.builder(
                            itemCount: favorites.items.length,
                            itemBuilder: (context, index) =>
                                _buildCard(favorites.items[index], favorites),
                          )
                        : SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              mainAxisExtent: 348,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildCard(
                                favorites.items[index],
                                favorites,
                                bottomMargin: 0,
                              ),
                              childCount: favorites.items.length,
                            ),
                          ),
                  ),
                  if (favorites.hasMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 24),
                        child: Center(
                          child: CircularProgressIndicator(color: AppBrand.green),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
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
      isFavorite: true,
      isFavoriteBusy: favorites.isToggling(item.id),
      onFavoriteTap: () => _toggle(item),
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
