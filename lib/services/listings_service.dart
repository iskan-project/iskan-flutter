import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/listing_models.dart';

class ListingsService {
  final Dio _dio;

  ListingsService({DioClient? dioClient})
      : _dio = (dioClient ?? DioClient()).dio;

  Future<PaginatedListings> getListings({
    int page = 1,
    int limit = 20,
    ListingFilters filters = const ListingFilters(),
  }) async {
    final res = await _dio.get(
      ApiConstants.listings,
      queryParameters: filters.toQueryParameters(page: page, limit: limit),
      options: Options(extra: {'skipAuth': true, 'skipRefresh': true}),
    );
    return PaginatedListings.fromJson(res.data);
  }

  Future<ListingModel> getListingDetails(String id) async {
    final res = await _dio.get(
      ApiConstants.listingDetails(id),
      options: Options(extra: {'skipAuth': true, 'skipRefresh': true}),
    );
    final body = res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : <String, dynamic>{};
    return ListingModel.fromJson(body);
  }
}
