import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/listing_models.dart';

class OwnerListingsService {
  final Dio _dio;

  OwnerListingsService({DioClient? dioClient})
      : _dio = (dioClient ?? DioClient()).dio;

  Future<PaginatedListings> getMyListings({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }
    final res = await _dio.get(
      ApiConstants.ownerListings,
      queryParameters: params,
    );
    return PaginatedListings.fromJson(res.data);
  }

  Future<ListingModel> getListing(String id) async {
    final res = await _dio.get(ApiConstants.ownerListing(id));
    return ListingModel.fromJson(_asMap(res.data));
  }

  Future<ListingModel> createListing(ListingUpsertPayload payload) async {
    final res = await _dio.post(
      ApiConstants.ownerListings,
      data: payload.toJson(includeNullables: false),
    );
    return ListingModel.fromJson(_asMap(res.data));
  }

  Future<ListingModel> updateListing(
    String id,
    Map<String, dynamic> patchData,
  ) async {
    final res = await _dio.patch(
      ApiConstants.ownerListing(id),
      data: patchData,
    );
    return ListingModel.fromJson(_asMap(res.data));
  }

  Future<void> deleteListing(String id) async {
    await _dio.delete(ApiConstants.ownerListing(id));
  }

  Future<ListingModel> submitForReview(String id) async {
    final res = await _dio.post(ApiConstants.ownerListingSubmit(id));
    return ListingModel.fromJson(_asMap(res.data));
  }

  Future<ListingModel> closeListing(String id) async {
    final res = await _dio.post(ApiConstants.ownerListingClose(id));
    return ListingModel.fromJson(_asMap(res.data));
  }

  Future<ListingModel> markSold(String id) async {
    final res = await _dio.post(ApiConstants.ownerListingSold(id));
    return ListingModel.fromJson(_asMap(res.data));
  }

  Future<ListingModel> markRented(String id) async {
    final res = await _dio.post(ApiConstants.ownerListingRented(id));
    return ListingModel.fromJson(_asMap(res.data));
  }

  /// Upload a listing image using bytes so it works identically on Web & Mobile.
  Future<ListingImageModel> uploadImage({
    required String listingId,
    required Uint8List bytes,
    required String filename,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final res = await _dio.post(
      ApiConstants.ownerListingImages(listingId),
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    return ListingImageModel.fromJson(_asMap(res.data));
  }

  Future<void> deleteImage(String listingId, String imageId) async {
    await _dio.delete(ApiConstants.ownerListingImage(listingId, imageId));
  }

  Future<ListingModel> setMainImage(String listingId, String imageId) async {
    final res = await _dio.patch(
      ApiConstants.ownerListingImageMain(listingId, imageId),
    );
    return ListingModel.fromJson(_asMap(res.data));
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    return raw is Map<String, dynamic> ? raw : <String, dynamic>{};
  }
}
