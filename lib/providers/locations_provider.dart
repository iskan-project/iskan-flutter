import 'package:flutter/foundation.dart';
import '../core/network/api_error_mapper.dart';
import '../models/location_models.dart';
import '../services/locations_service.dart';

class LocationsProvider extends ChangeNotifier {
  final LocationsService _service;

  LocationsProvider({LocationsService? service})
      : _service = service ?? LocationsService();

  List<GovernorateModel> _governorates = const [];
  final Map<String, List<AreaModel>> _areasCache = {};
  bool _isLoadingGovernorates = false;
  final Set<String> _loadingAreaGovIds = {};
  String? _errorMessage;

  List<GovernorateModel> get governorates => _governorates;
  bool get isLoadingGovernorates => _isLoadingGovernorates;
  String? get errorMessage => _errorMessage;

  List<AreaModel> areasFor(String? governorateId) {
    if (governorateId == null || governorateId.isEmpty) return const [];
    return _areasCache[governorateId] ?? const [];
  }

  bool isLoadingAreas(String? governorateId) {
    if (governorateId == null || governorateId.isEmpty) return false;
    return _loadingAreaGovIds.contains(governorateId);
  }

  Future<List<GovernorateModel>> loadGovernorates({bool force = false}) async {
    if (_governorates.isNotEmpty && !force) return _governorates;
    if (_isLoadingGovernorates) return _governorates;

    _isLoadingGovernorates = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _governorates = await _service.getGovernorates();
    } catch (e) {
      _errorMessage = ApiErrorMapper.map(e);
    } finally {
      _isLoadingGovernorates = false;
      notifyListeners();
    }
    return _governorates;
  }

  Future<List<AreaModel>> loadAreas(
    String governorateId, {
    bool force = false,
  }) async {
    if (_areasCache.containsKey(governorateId) && !force) {
      return _areasCache[governorateId]!;
    }
    if (_loadingAreaGovIds.contains(governorateId)) {
      return _areasCache[governorateId] ?? const [];
    }

    _loadingAreaGovIds.add(governorateId);
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await _service.getAreasByGovernorate(governorateId);
      _areasCache[governorateId] = list;
    } catch (e) {
      _errorMessage = ApiErrorMapper.map(e);
    } finally {
      _loadingAreaGovIds.remove(governorateId);
      notifyListeners();
    }
    return _areasCache[governorateId] ?? const [];
  }
}
