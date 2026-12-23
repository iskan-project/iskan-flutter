class InquiryModel {
  final String id;
  final String listingId;
  final String? listingTitle;
  final String? seekerId;
  final String? seekerName;
  final String? ownerId;
  final String question;
  final String? answer;
  final DateTime? createdAt;
  final DateTime? answeredAt;

  const InquiryModel({
    required this.id,
    required this.listingId,
    this.listingTitle,
    this.seekerId,
    this.seekerName,
    this.ownerId,
    required this.question,
    this.answer,
    this.createdAt,
    this.answeredAt,
  });

  bool get isAnswered => answer != null && answer!.trim().isNotEmpty;

  factory InquiryModel.fromJson(Map<String, dynamic> json) {
    final listing = json['listing'];
    final seeker = json['seeker'];

    return InquiryModel(
      id: (json['id'] ?? '').toString(),
      listingId: (json['listingId'] ??
              (listing is Map<String, dynamic> ? listing['id'] : null) ??
              '')
          .toString(),
      listingTitle: listing is Map<String, dynamic>
          ? listing['title']?.toString()
          : json['listingTitle']?.toString(),
      seekerId: (json['seekerId'] ??
              (seeker is Map<String, dynamic> ? seeker['id'] : null))
          ?.toString(),
      seekerName: seeker is Map<String, dynamic>
          ? (seeker['fullName'] ?? seeker['name'])?.toString()
          : json['seekerName']?.toString(),
      ownerId: json['ownerId']?.toString(),
      question: (json['question'] ?? '').toString(),
      answer: json['answer']?.toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      answeredAt: DateTime.tryParse((json['answeredAt'] ?? '').toString()),
    );
  }
}

class PaginatedInquiries {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final List<InquiryModel> items;

  const PaginatedInquiries({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.items,
  });

  factory PaginatedInquiries.fromJson(dynamic raw) {
    if (raw is List) {
      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(InquiryModel.fromJson)
          .toList();
      return PaginatedInquiries(
        total: items.length,
        page: 1,
        limit: items.length,
        totalPages: 1,
        items: items,
      );
    }

    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final rawItems = map['items'] ?? map['data'] ?? const [];
    final items = rawItems is List
        ? rawItems
            .whereType<Map<String, dynamic>>()
            .map(InquiryModel.fromJson)
            .toList()
        : const <InquiryModel>[];

    int parseInt(dynamic v, int fallback) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? fallback;
    }

    return PaginatedInquiries(
      total: parseInt(map['total'], items.length),
      page: parseInt(map['page'], 1),
      limit: parseInt(map['limit'], 20),
      totalPages: parseInt(map['totalPages'], items.isEmpty ? 0 : 1),
      items: items,
    );
  }
}
