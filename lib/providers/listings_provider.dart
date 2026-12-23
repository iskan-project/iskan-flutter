import 'package:flutter/foundation.dart';
import '../core/network/api_error_mapper.dart';
import '../models/listing_models.dart';
import '../services/listings_service.dart';

class ListingsProvider extends ChangeNotifier {
  final ListingsService _service;

  ListingsProvider({ListingsService? service})
      : _service = service ?? ListingsService();

  List<ListingModel> _items = [];
  ListingFilters _filters = const ListingFilters();
  int _page = 1;
  int _totalPages = 0;
  int _total = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _loadMoreError;

  List<ListingModel> get items => _items;
  ListingFilters get filters => _filters;
  int get page => _page;
  int get totalPages => _totalPages;
  int get total => _total;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _page < _totalPages;
  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;

  Future<void> loadInitial({ListingFilters? filters}) async {
    if (filters != null) {
      _filters = filters;
    }
    _page = 1;
    _totalPages = 0;
    _isLoading = true;
    _errorMessage = null;
    _loadMoreError = null;
    notifyListeners();

    try {
      final result = await _service.getListings(page: 1, filters: _filters);
      _items = result.items;
      _page = result.page;
      _totalPages = result.totalPages;
      _total = result.total;
    } catch (e) {
      _errorMessage = ApiErrorMapper.map(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;

    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final nextPage = _page + 1;
      final result = await _service.getListings(
        page: nextPage,
        filters: _filters,
      );
      _items = [..._items, ...result.items];
      _page = result.page;
      _totalPages = result.totalPages;
      _total = result.total;
    } catch (e) {
      _loadMoreError = ApiErrorMapper.map(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> applyFilters(ListingFilters filters) async {
    await loadInitial(filters: filters);
  }

  Future<void> updateSearch(String query) async {
    final trimmed = query.trim();
    await loadInitial(
      filters: trimmed.isEmpty
          ? _filters.copyWith(clearQ: true)
          : _filters.copyWith(q: trimmed),
    );
  }

  Future<void> clearFilters() async {
    await loadInitial(filters: const ListingFilters());
  }

  Future<ListingModel> fetchDetails(String id) {
    return _service.getListingDetails(id);
  }
}
