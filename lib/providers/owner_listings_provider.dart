import 'package:flutter/foundation.dart';
import '../core/network/api_error_mapper.dart';
import '../models/listing_models.dart';
import '../services/owner_listings_service.dart';

class OwnerListingsProvider extends ChangeNotifier {
  final OwnerListingsService _service;

  OwnerListingsProvider({OwnerListingsService? service})
      : _service = service ?? OwnerListingsService();

  List<ListingModel> _items = [];
  String? _statusFilter;
  int _page = 1;
  int _totalPages = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _actionError;

  List<ListingModel> get items => _items;
  String? get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSubmitting => _isSubmitting;
  bool get hasMore => _page < _totalPages;
  String? get errorMessage => _errorMessage;
  String? get actionError => _actionError;

  void reset() {
    _items = [];
    _statusFilter = null;
    _page = 1;
    _totalPages = 0;
    _errorMessage = null;
    _actionError = null;
    notifyListeners();
  }

  Future<void> loadInitial({String? status}) async {
    _statusFilter = status;
    _page = 1;
    _totalPages = 0;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getMyListings(page: 1, status: _statusFilter);
      _items = result.items;
      _page = result.page;
      _totalPages = result.totalPages;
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
    notifyListeners();

    try {
      final result = await _service.getMyListings(
        page: _page + 1,
        status: _statusFilter,
      );
      _items = [..._items, ...result.items];
      _page = result.page;
      _totalPages = result.totalPages;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<ListingModel?> createListing(ListingUpsertPayload payload) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final created = await _service.createListing(payload);
      _items = [created, ..._items];
      return created;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<ListingModel?> updateListing(
    String id,
    Map<String, dynamic> patchData,
  ) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final updated = await _service.updateListing(id, patchData);
      _replaceItem(updated);
      return updated;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteListing(String id) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      await _service.deleteListing(id);
      _items.removeWhere((item) => item.id == id);
      return true;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<ListingModel?> submitForReview(String id) =>
      _runStatusAction(() => _service.submitForReview(id));

  Future<ListingModel?> closeListing(String id) =>
      _runStatusAction(() => _service.closeListing(id));

  Future<ListingModel?> markSold(String id) =>
      _runStatusAction(() => _service.markSold(id));

  Future<ListingModel?> markRented(String id) =>
      _runStatusAction(() => _service.markRented(id));

  Future<ListingImageModel?> uploadImage({
    required String listingId,
    required Uint8List bytes,
    required String filename,
  }) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final img = await _service.uploadImage(
        listingId: listingId,
        bytes: bytes,
        filename: filename,
      );
      final refreshed = await _service.getListing(listingId);
      _replaceItem(refreshed);
      return img;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<ListingModel?> deleteImage(String listingId, String imageId) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      await _service.deleteImage(listingId, imageId);
      final refreshed = await _service.getListing(listingId);
      _replaceItem(refreshed);
      return refreshed;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<ListingModel?> setMainImage(String listingId, String imageId) =>
      _runStatusAction(() => _service.setMainImage(listingId, imageId));

  Future<ListingModel?> refreshListing(String id) async {
    try {
      final updated = await _service.getListing(id);
      _replaceItem(updated);
      notifyListeners();
      return updated;
    } catch (_) {
      return null;
    }
  }

  Future<ListingModel?> _runStatusAction(
    Future<ListingModel> Function() action,
  ) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final updated = await action();
      _replaceItem(updated);
      return updated;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _replaceItem(ListingModel updated) {
    final idx = _items.indexWhere((e) => e.id == updated.id);
    if (idx >= 0) {
      _items[idx] = updated;
    } else {
      _items = [updated, ..._items];
    }
  }
}
