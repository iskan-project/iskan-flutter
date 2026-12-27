import 'location_models.dart';

class ListingImageModel {
  final String id;
  final String url;
  final int position;

  const ListingImageModel({
    required this.id,
    required this.url,
    required this.position,
  });

  factory ListingImageModel.fromJson(Map<String, dynamic> json) {
    final pos = json['position'];
    return ListingImageModel(
      id: (json['id'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      position: pos is int ? pos : int.tryParse(pos?.toString() ?? '') ?? 0,
    );
  }
}

class ListingModel {
  final String id;
  final String title;
  final String description;
  final String propertyType; // APARTMENT, HOUSE, LAND
  final String listingType; // SALE, RENT
  final String price; // Returned as string e.g. "1200.00"
  final String currency; // ILS, USD
  final String areaSqm; // Returned as string e.g. "100.00"
  final int? rooms;
  final int? bathrooms;
  final int? floor;
  final String? condition; // NEW, USED, NEEDS_MAINTENANCE
  final String status; // DRAFT, PENDING_REVIEW, PUBLISHED, REJECTED, SOLD, RENTED, CLOSED, HIDDEN
  final String areaId;
  final AreaModel? area;
  final List<ListingImageModel> images;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  // Owner-only field
  final String? detailedAddress;
  // Owner & Admin fields
  final String? rejectionReason;
  final String? ownerId;
  // Optional availability flag from favorites endpoint
  final bool? isAvailable;

  const ListingModel({
    required this.id,
    required this.title,
    required this.description,
    required this.propertyType,
    required this.listingType,
    required this.price,
    required this.currency,
    required this.areaSqm,
    this.rooms,
    this.bathrooms,
    this.floor,
    this.condition,
    required this.status,
    required this.areaId,
    this.area,
    this.images = const [],
    this.createdAt,
    this.updatedAt,
    this.detailedAddress,
    this.rejectionReason,
    this.ownerId,
    this.isAvailable,
  });

  String? get mainImageUrl => images.isNotEmpty ? images.first.url : null;

  double? get priceValue => double.tryParse(price);
  double? get areaSqmValue => double.tryParse(areaSqm);

  String get formattedPrice {
    final v = double.tryParse(price);
    final numText = v == null
        ? price
        : (v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2));
    final cur = currencyLabel(currency);
    return '$numText $cur';
  }

  String get formattedArea {
    final v = double.tryParse(areaSqm);
    final numText = v == null
        ? areaSqm
        : (v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2));
    return '$numText م²';
  }

  String get locationText {
    final gov = area?.governorate?.nameAr;
    final areaName = area?.nameAr;
    if (gov != null && gov.isNotEmpty && areaName != null && areaName.isNotEmpty) {
      return '$gov - $areaName';
    }
    if (areaName != null && areaName.isNotEmpty) return areaName;
    if (gov != null && gov.isNotEmpty) return gov;
    return 'غير محدد';
  }

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final imagesList = <ListingImageModel>[];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is Map<String, dynamic>) {
          imagesList.add(ListingImageModel.fromJson(item));
        }
      }
      imagesList.sort((a, b) => a.position.compareTo(b.position));
    }

    int? toInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    final rawArea = json['area'];
    return ListingModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      propertyType: (json['propertyType'] ?? '').toString(),
      listingType: (json['listingType'] ?? '').toString(),
      price: (json['price'] ?? '0').toString(),
      currency: (json['currency'] ?? 'ILS').toString(),
      areaSqm: (json['areaSqm'] ?? '0').toString(),
      rooms: toInt(json['rooms']),
      bathrooms: toInt(json['bathrooms']),
      floor: toInt(json['floor']),
      condition: json['condition']?.toString(),
      status: (json['status'] ?? 'PUBLISHED').toString(),
      areaId: (json['areaId'] ?? '').toString(),
      area: rawArea is Map<String, dynamic> ? AreaModel.fromJson(rawArea) : null,
      images: imagesList,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()),
      detailedAddress: json['detailedAddress']?.toString(),
      rejectionReason: json['rejectionReason']?.toString(),
      ownerId: json['ownerId']?.toString(),
      isAvailable: json['available'] is bool
          ? json['available'] as bool
          : (json['isAvailable'] is bool ? json['isAvailable'] as bool : null),
    );
  }

  static String propertyTypeLabel(String value) {
    switch (value.toUpperCase()) {
      case 'APARTMENT':
        return 'شقة';
      case 'HOUSE':
        return 'منزل';
      case 'LAND':
        return 'أرض';
      default:
        return value;
    }
  }

  static String listingTypeLabel(String value) {
    switch (value.toUpperCase()) {
      case 'SALE':
        return 'للبيع';
      case 'RENT':
        return 'للإيجار';
      default:
        return value;
    }
  }

  static String currencyLabel(String value) {
    switch (value.toUpperCase()) {
      case 'ILS':
        return 'شيكل';
      case 'USD':
        return 'دولار';
      default:
        return value;
    }
  }

  static String conditionLabel(String? value) {
    switch ((value ?? '').toUpperCase()) {
      case 'NEW':
        return 'جديد';
      case 'USED':
        return 'مستعمل';
      case 'NEEDS_MAINTENANCE':
        return 'يحتاج صيانة';
      default:
        return 'غير محدد';
    }
  }

  static String statusLabel(String value) {
    switch (value.toUpperCase()) {
      case 'DRAFT':
        return 'مسودة';
      case 'PENDING_REVIEW':
        return 'قيد المراجعة';
      case 'PUBLISHED':
        return 'منشور';
      case 'REJECTED':
        return 'مرفوض';
      case 'SOLD':
        return 'تم البيع';
      case 'RENTED':
        return 'تم التأجير';
      case 'CLOSED':
        return 'مغلق';
      case 'HIDDEN':
        return 'مخفي';
      default:
        return value;
    }
  }

  static String sortLabel(String value) {
    switch (value.toUpperCase()) {
      case 'NEWEST':
        return 'الأحدث';
      case 'PRICE_ASC':
        return 'السعر: من الأقل للأعلى';
      case 'PRICE_DESC':
        return 'السعر: من الأعلى للأقل';
      case 'AREA_ASC':
        return 'المساحة: من الأصغر للأكبر';
      case 'AREA_DESC':
        return 'المساحة: من الأكبر للأصغر';
      default:
        return value;
    }
  }
}

class PaginatedListings {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final List<ListingModel> items;

  const PaginatedListings({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.items,
  });

  bool get hasMore => page < totalPages;

  factory PaginatedListings.fromJson(dynamic raw) {
    if (raw is List) {
      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(ListingModel.fromJson)
          .toList();
      return PaginatedListings(
        total: items.length,
        page: 1,
        limit: items.length,
        totalPages: 1,
        items: items,
      );
    }

    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final rawItems = map['items'] ?? map['data'] ?? const [];
    final items = <ListingModel>[];
    if (rawItems is List) {
      for (final entry in rawItems) {
        if (entry is Map<String, dynamic>) {
          if (entry['listing'] is Map<String, dynamic>) {
            final nested = Map<String, dynamic>.from(
              entry['listing'] as Map<String, dynamic>,
            );
            if (entry['available'] != null) {
              nested['available'] = entry['available'];
            }
            items.add(ListingModel.fromJson(nested));
          } else {
            items.add(ListingModel.fromJson(entry));
          }
        }
      }
    }

    int parseInt(dynamic v, int fallback) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? fallback;
    }

    return PaginatedListings(
      total: parseInt(map['total'], items.length),
      page: parseInt(map['page'], 1),
      limit: parseInt(map['limit'], 20),
      totalPages: parseInt(map['totalPages'], items.isEmpty ? 0 : 1),
      items: items,
    );
  }
}

class ListingFilters {
  final String? q;
  final String? governorateId;
  final String? areaId;
  final String? propertyType;
  final String? listingType;
  final String? currency;
  final num? minPrice;
  final num? maxPrice;
  final num? minArea;
  final num? maxArea;
  final String sort; // NEWEST, PRICE_ASC, PRICE_DESC, AREA_ASC, AREA_DESC

  const ListingFilters({
    this.q,
    this.governorateId,
    this.areaId,
    this.propertyType,
    this.listingType,
    this.currency,
    this.minPrice,
    this.maxPrice,
    this.minArea,
    this.maxArea,
    this.sort = 'NEWEST',
  });

  bool get hasActiveFilters =>
      (q != null && q!.trim().isNotEmpty) ||
      governorateId != null ||
      areaId != null ||
      propertyType != null ||
      listingType != null ||
      currency != null ||
      minPrice != null ||
      maxPrice != null ||
      minArea != null ||
      maxArea != null ||
      sort != 'NEWEST';

  int get activeFilterCount {
    int count = 0;
    if (governorateId != null) count++;
    if (areaId != null) count++;
    if (propertyType != null) count++;
    if (listingType != null) count++;
    if (currency != null) count++;
    if (minPrice != null || maxPrice != null) count++;
    if (minArea != null || maxArea != null) count++;
    if (sort != 'NEWEST') count++;
    return count;
  }

  Map<String, dynamic> toQueryParameters({
    required int page,
    int limit = 20,
  }) {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sort': sort,
    };
    if (q != null && q!.trim().isNotEmpty) params['q'] = q!.trim();
    if (governorateId != null && governorateId!.isNotEmpty) {
      params['governorateId'] = governorateId;
    }
    if (areaId != null && areaId!.isNotEmpty) params['areaId'] = areaId;
    if (propertyType != null && propertyType!.isNotEmpty) {
      params['propertyType'] = propertyType;
    }
    if (listingType != null && listingType!.isNotEmpty) {
      params['listingType'] = listingType;
    }
    if (currency != null && currency!.isNotEmpty) params['currency'] = currency;
    if (minPrice != null) params['minPrice'] = minPrice;
    if (maxPrice != null) params['maxPrice'] = maxPrice;
    if (minArea != null) params['minArea'] = minArea;
    if (maxArea != null) params['maxArea'] = maxArea;
    return params;
  }

  ListingFilters copyWith({
    String? q,
    bool clearQ = false,
    String? governorateId,
    bool clearGovernorate = false,
    String? areaId,
    bool clearArea = false,
    String? propertyType,
    bool clearPropertyType = false,
    String? listingType,
    bool clearListingType = false,
    String? currency,
    bool clearCurrency = false,
    num? minPrice,
    bool clearMinPrice = false,
    num? maxPrice,
    bool clearMaxPrice = false,
    num? minArea,
    bool clearMinArea = false,
    num? maxArea,
    bool clearMaxArea = false,
    String? sort,
  }) {
    return ListingFilters(
      q: clearQ ? null : (q ?? this.q),
      governorateId:
          clearGovernorate ? null : (governorateId ?? this.governorateId),
      areaId: clearArea ? null : (areaId ?? this.areaId),
      propertyType:
          clearPropertyType ? null : (propertyType ?? this.propertyType),
      listingType: clearListingType ? null : (listingType ?? this.listingType),
      currency: clearCurrency ? null : (currency ?? this.currency),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      minArea: clearMinArea ? null : (minArea ?? this.minArea),
      maxArea: clearMaxArea ? null : (maxArea ?? this.maxArea),
      sort: sort ?? this.sort,
    );
  }
}

/// Request DTO matching Swagger `CreateListingDto` / `UpdateListingDto`.
class ListingUpsertPayload {
  final String title;
  final String description;
  final String propertyType;
  final String listingType;
  final num price;
  final String currency;
  final num areaSqm;
  final String areaId;
  final String detailedAddress;
  final int? rooms;
  final int? bathrooms;
  final int? floor;
  final String? condition;

  const ListingUpsertPayload({
    required this.title,
    required this.description,
    required this.propertyType,
    required this.listingType,
    required this.price,
    required this.currency,
    required this.areaSqm,
    required this.areaId,
    required this.detailedAddress,
    this.rooms,
    this.bathrooms,
    this.floor,
    this.condition,
  });

  Map<String, dynamic> toJson({bool includeNullables = true}) {
    final map = <String, dynamic>{
      'title': title.trim(),
      'description': description.trim(),
      'propertyType': propertyType,
      'listingType': listingType,
      'price': price,
      'currency': currency,
      'areaSqm': areaSqm,
      'areaId': areaId,
      'detailedAddress': detailedAddress.trim(),
    };
    if (includeNullables || rooms != null) map['rooms'] = rooms;
    if (includeNullables || bathrooms != null) map['bathrooms'] = bathrooms;
    if (includeNullables || floor != null) map['floor'] = floor;
    if (includeNullables || condition != null) map['condition'] = condition;
    return map;
  }
}
