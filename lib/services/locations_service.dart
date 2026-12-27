import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/location_models.dart';

class LocationsService {
  final Dio _dio;

  LocationsService({DioClient? dioClient})
      : _dio = (dioClient ?? DioClient()).dio;

  Future<List<GovernorateModel>> getGovernorates() async {
    final res = await _dio.get(
      ApiConstants.governorates,
      options: Options(extra: {'skipAuth': true, 'skipRefresh': true}),
    );
    final raw = res.data;
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(GovernorateModel.fromJson)
          .toList();
    }
    return const [];
  }

  Future<List<AreaModel>> getAreasByGovernorate(String governorateId) async {
    final res = await _dio.get(
      ApiConstants.governorateAreas(governorateId),
      options: Options(extra: {'skipAuth': true, 'skipRefresh': true}),
    );
    final raw = res.data;
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(AreaModel.fromJson)
          .toList();
    }
    return const [];
  }
}
