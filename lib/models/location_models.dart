class GovernorateModel {
  final String id;
  final String nameAr;
  final String nameEn;

  const GovernorateModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  factory GovernorateModel.fromJson(Map<String, dynamic> json) {
    return GovernorateModel(
      id: (json['id'] ?? '').toString(),
      nameAr: (json['nameAr'] ?? '').toString(),
      nameEn: (json['nameEn'] ?? '').toString(),
    );
  }
}

class AreaModel {
  final String id;
  final String governorateId;
  final String nameAr;
  final String nameEn;
  final GovernorateModel? governorate;

  const AreaModel({
    required this.id,
    required this.governorateId,
    required this.nameAr,
    required this.nameEn,
    this.governorate,
  });

  factory AreaModel.fromJson(Map<String, dynamic> json) {
    final govJson = json['governorate'];
    return AreaModel(
      id: (json['id'] ?? '').toString(),
      governorateId: (json['governorateId'] ?? '').toString(),
      nameAr: (json['nameAr'] ?? '').toString(),
      nameEn: (json['nameEn'] ?? '').toString(),
      governorate: govJson is Map<String, dynamic>
          ? GovernorateModel.fromJson(govJson)
          : null,
    );
  }
}
