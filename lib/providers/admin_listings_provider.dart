import 'package:flutter/foundation.dart';
import '../core/network/api_error_mapper.dart';
import '../models/listing_models.dart';
import '../services/admin_listings_service.dart';

class AdminListingsProvider extends ChangeNotifier {
  final AdminListingsService _service;

  AdminListingsProvider({AdminListingsService? service})
      : _service = service ?? AdminListingsService();

  List<ListingModel> _pending = [];
  int _page = 1;
  int _totalPages = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _actionError;

  List<ListingModel> get pending => _pending;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSubmitting => _isSubmitting;
  bool get hasMore => _page < _totalPages;
  String? get errorMessage => _errorMessage;
  String? get actionError => _actionError;

  void reset() {
    _pending = [];
    _page = 1;
    _totalPages = 0;
    _errorMessage = null;
    _actionError = null;
    notifyListeners();
  }

  Future<void> loadPending() async {
    _page = 1;
    _totalPages = 0;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getPendingListings(page: 1, limit: 20);
      _pending = result.items;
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
      final result =
          await _service.getPendingListings(page: _page + 1, limit: 20);
      _pending = [..._pending, ...result.items];
      _page = result.page;
      _totalPages = result.totalPages;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<bool> approve(String id) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      await _service.approveListing(id);
      _pending.removeWhere((e) => e.id == id);
      return true;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> reject(String id, String reason) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      await _service.rejectListing(id, reason);
      _pending.removeWhere((e) => e.id == id);
      return true;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> hide(String id) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      await _service.hideListing(id);
      _pending.removeWhere((e) => e.id == id);
      return true;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<List<BulkApproveItemResult>?> bulkApprove(List<String> ids) async {
    if (ids.isEmpty) return const [];
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final results = await _service.bulkApprove(ids);
      final approvedIds =
          results.where((r) => r.approved).map((r) => r.id).toSet();
      _pending.removeWhere((e) => approvedIds.contains(e.id));
      return results;
    } catch (e) {
      _actionError = ApiErrorMapper.map(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
