import 'package:flutter/foundation.dart';
import '../core/network/api_error_mapper.dart';
import '../models/inquiry_model.dart';
import '../services/inquiries_service.dart';

class InquiriesProvider extends ChangeNotifier {
  final InquiriesService _service;

  InquiriesProvider({InquiriesService? service})
      : _service = service ?? InquiriesService();

  List<InquiryModel> _items = [];
  int _page = 1;
  int _totalPages = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _actionError;

  List<InquiryModel> get items => _items;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSubmitting => _isSubmitting;
  bool get hasMore => _page < _totalPages;
  String? get errorMessage => _errorMessage;
  String? get actionError => _actionError;

  void reset() {
    _items = [];
    _page = 1;
    _totalPages = 0;
    _errorMessage = null;
    _actionError = null;
    notifyListeners();
  }

  Future<void> loadInitial() async {
    _page = 1;
    _totalPages = 0;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getInquiries(page: 1, limit: 20);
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
      final result = await _service.getInquiries(page: _page + 1, limit: 20);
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

  Future<String?> askQuestion({
    required String listingId,
    required String question,
  }) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final created = await _service.askQuestion(
        listingId: listingId,
        question: question,
      );
      if (created != null) {
        _items = [created, ..._items];
      }
      return null;
    } catch (e) {
      final msg = ApiErrorMapper.map(e);
      _actionError = msg;
      return msg;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> answerInquiry({
    required String inquiryId,
    required String answer,
  }) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final updated = await _service.answerInquiry(
        inquiryId: inquiryId,
        answer: answer,
      );
      if (updated != null) {
        final idx = _items.indexWhere((e) => e.id == inquiryId);
        if (idx >= 0) _items[idx] = updated;
      } else {
        await loadInitial();
      }
      return null;
    } catch (e) {
      final msg = ApiErrorMapper.map(e);
      _actionError = msg;
      return msg;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
