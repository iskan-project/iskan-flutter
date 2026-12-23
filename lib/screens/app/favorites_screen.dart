import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/providers/favorites_provider.dart';
import 'package:iskan_project/screens/app/listing_details_screen.dart';
import 'package:iskan_project/widgets/listing_card.dart';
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

    return Directionality(
      textDirection: TextDirection.rtl,
      child: RefreshIndicator(
        color: AppBrand.green,
        onRefresh: () => favorites.loadFavorites(),
        child: ListView.builder(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: favorites.items.length + (favorites.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= favorites.items.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(color: AppBrand.green),
                ),
              );
            }
            final item = favorites.items[index];
            return ListingCard(
              listing: item,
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
          },
        ),
      ),
    );
  }
}
