import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../network/dio_client.dart';

class HealthService {
  final Dio _dio;

  HealthService({DioClient? dioClient}) : _dio = (dioClient ?? DioClient()).dio;

  Future<bool> isLive() async {
    final res = await _dio.get(
      ApiConstants.healthLive,
      options: Options(extra: {'skipAuth': true, 'skipRefresh': true}),
    );
    return res.statusCode == 200;
  }

  Future<bool> isReady() async {
    final res = await _dio.get(
      ApiConstants.healthReady,
      options: Options(extra: {'skipAuth': true, 'skipRefresh': true}),
    );
    return res.statusCode == 200;
  }
}
