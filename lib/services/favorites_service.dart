import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/listing_models.dart';

class FavoritesService {
  final Dio _dio;

  FavoritesService({DioClient? dioClient})
      : _dio = (dioClient ?? DioClient()).dio;

  /// Swagger: PUT /api/favorites/{id}
  Future<void> addFavorite(String listingId) async {
    await _dio.put(ApiConstants.favoriteItem(listingId));
  }

  /// Swagger: DELETE /api/favorites/{id}
  Future<void> removeFavorite(String listingId) async {
    await _dio.delete(ApiConstants.favoriteItem(listingId));
  }

  /// Swagger: GET /api/favorites?page=1&limit=20
  Future<PaginatedListings> getFavorites({
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _dio.get(
      ApiConstants.favorites,
      queryParameters: {'page': page, 'limit': limit},
    );
    return PaginatedListings.fromJson(res.data);
  }
}
