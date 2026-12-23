import 'package:flutter/foundation.dart';
import '../core/network/api_error_mapper.dart';
import '../models/listing_models.dart';
import '../services/favorites_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final FavoritesService _service;

  FavoritesProvider({FavoritesService? service})
      : _service = service ?? FavoritesService();

  List<ListingModel> _items = [];
  final Set<String> _favoriteIds = {};
  final Set<String> _togglingIds = {};
  int _page = 1;
  int _totalPages = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _initialized = false;
  String? _errorMessage;

  List<ListingModel> get items => _items;
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _page < _totalPages;
  bool get initialized => _initialized;
  String? get errorMessage => _errorMessage;

  bool isFavorite(String listingId) => _favoriteIds.contains(listingId);
  bool isToggling(String listingId) => _togglingIds.contains(listingId);

  void reset() {
    _items = [];
    _favoriteIds.clear();
    _togglingIds.clear();
    _page = 1;
    _totalPages = 0;
    _initialized = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadFavorites({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final result = await _service.getFavorites(page: 1, limit: 20);
      _items = result.items;
      _page = result.page;
      _totalPages = result.totalPages;
      _favoriteIds
        ..clear()
        ..addAll(result.items.map((e) => e.id).where((id) => id.isNotEmpty));
      _initialized = true;
      _errorMessage = null;
    } catch (e) {
      if (!silent) {
        _errorMessage = ApiErrorMapper.map(e);
      }
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _service.getFavorites(page: _page + 1, limit: 20);
      _items = [..._items, ...result.items];
      _page = result.page;
      _totalPages = result.totalPages;
      _favoriteIds.addAll(
        result.items.map((e) => e.id).where((id) => id.isNotEmpty),
      );
    } catch (e) {
      _errorMessage = ApiErrorMapper.map(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Returns null on success, or an error message on failure.
  Future<String?> toggleFavorite(ListingModel listing) async {
    final id = listing.id;
    if (_togglingIds.contains(id)) return null;

    final wasFavorite = _favoriteIds.contains(id);
    _togglingIds.add(id);

    // Optimistic update for snappy UX across Home, Details, and Favorites.
    if (wasFavorite) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();

    try {
      if (wasFavorite) {
        await _service.removeFavorite(id);
        _items.removeWhere((item) => item.id == id);
      } else {
        await _service.addFavorite(id);
        if (!_items.any((item) => item.id == id)) {
          _items = [listing, ..._items];
        }
      }
      return null;
    } catch (e) {
      // Rollback on failure
      if (wasFavorite) {
        _favoriteIds.add(id);
      } else {
        _favoriteIds.remove(id);
      }
      return ApiErrorMapper.map(e);
    } finally {
      _togglingIds.remove(id);
      notifyListeners();
    }
  }
}
