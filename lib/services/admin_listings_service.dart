import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/listing_models.dart';

class BulkApproveItemResult {
  final String id;
  final bool approved;
  final String? reason;

  const BulkApproveItemResult({
    required this.id,
    required this.approved,
    this.reason,
  });

  factory BulkApproveItemResult.fromJson(Map<String, dynamic> json) {
    return BulkApproveItemResult(
      id: (json['id'] ?? '').toString(),
      approved: json['approved'] == true,
      reason: json['reason']?.toString(),
    );
  }
}

class AdminListingsService {
  final Dio _dio;

  AdminListingsService({DioClient? dioClient})
      : _dio = (dioClient ?? DioClient()).dio;

  Future<PaginatedListings> getPendingListings({
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _dio.get(
      ApiConstants.adminPendingListings,
      queryParameters: {'page': page, 'limit': limit},
    );
    return PaginatedListings.fromJson(res.data);
  }

  Future<ListingModel> approveListing(String id) async {
    final res = await _dio.post(ApiConstants.adminApproveListing(id));
    return ListingModel.fromJson(
      res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{},
    );
  }

  Future<ListingModel> rejectListing(String id, String reason) async {
    final res = await _dio.post(
      ApiConstants.adminRejectListing(id),
      data: {'reason': reason.trim()},
    );
    return ListingModel.fromJson(
      res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{},
    );
  }

  Future<ListingModel> hideListing(String id) async {
    final res = await _dio.post(ApiConstants.adminHideListing(id));
    return ListingModel.fromJson(
      res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{},
    );
  }

  Future<List<BulkApproveItemResult>> bulkApprove(List<String> ids) async {
    final res = await _dio.post(
      ApiConstants.adminBulkApproveListings,
      data: {'ids': ids},
    );
    final raw = res.data;
    if (raw is Map<String, dynamic> && raw['results'] is List) {
      return (raw['results'] as List)
          .whereType<Map<String, dynamic>>()
          .map(BulkApproveItemResult.fromJson)
          .toList();
    }
    return const [];
  }
}
