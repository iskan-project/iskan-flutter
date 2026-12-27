import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/inquiry_model.dart';

class InquiriesService {
  final Dio _dio;

  InquiriesService({DioClient? dioClient})
      : _dio = (dioClient ?? DioClient()).dio;

  /// Swagger: POST /api/listings/{id}/inquiries  body: { "question": "..." }
  Future<InquiryModel?> askQuestion({
    required String listingId,
    required String question,
  }) async {
    final res = await _dio.post(
      ApiConstants.listingInquiries(listingId),
      data: {'question': question.trim()},
    );
    if (res.data is Map<String, dynamic>) {
      return InquiryModel.fromJson(res.data as Map<String, dynamic>);
    }
    return null;
  }

  /// Swagger: GET /api/inquiries?page=1&limit=20
  Future<PaginatedInquiries> getInquiries({
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _dio.get(
      ApiConstants.inquiries,
      queryParameters: {'page': page, 'limit': limit},
    );
    return PaginatedInquiries.fromJson(res.data);
  }

  /// Swagger: PATCH /api/inquiries/{id}/answer  body: { "answer": "..." }
  Future<InquiryModel?> answerInquiry({
    required String inquiryId,
    required String answer,
  }) async {
    final res = await _dio.patch(
      ApiConstants.answerInquiry(inquiryId),
      data: {'answer': answer.trim()},
    );
    if (res.data is Map<String, dynamic>) {
      return InquiryModel.fromJson(res.data as Map<String, dynamic>);
    }
    return null;
  }
}
