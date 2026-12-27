import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iskan_project/core/constants/api_constants.dart';
import 'package:iskan_project/core/network/api_error_mapper.dart';
import 'package:iskan_project/models/inquiry_model.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/models/location_models.dart';

void main() {
  group('ApiErrorMapper', () {
    test('reads string message from backend response', () {
      final err = DioException(
        requestOptions: RequestOptions(path: ApiConstants.login),
        response: Response(
          requestOptions: RequestOptions(path: ApiConstants.login),
          statusCode: 400,
          data: {'statusCode': 400, 'message': 'Invalid email format'},
        ),
        type: DioExceptionType.badResponse,
      );
      expect(ApiErrorMapper.mapDioError(err), 'Invalid email format');
    });

    test('joins list message from backend response', () {
      final err = DioException(
        requestOptions: RequestOptions(path: ApiConstants.register),
        response: Response(
          requestOptions: RequestOptions(path: ApiConstants.register),
          statusCode: 400,
          data: {
            'statusCode': 400,
            'message': ['email must be an email', 'password is too short'],
          },
        ),
        type: DioExceptionType.badResponse,
      );
      expect(
        ApiErrorMapper.mapDioError(err),
        'email must be an email\npassword is too short',
      );
    });

    test('falls back to Arabic message when body has no message', () {
      final err = DioException(
        requestOptions: RequestOptions(path: ApiConstants.adminPendingListings),
        response: Response(
          requestOptions: RequestOptions(path: ApiConstants.adminPendingListings),
          statusCode: 403,
          data: {},
        ),
        type: DioExceptionType.badResponse,
      );
      expect(ApiErrorMapper.mapDioError(err), 'ليس لديك صلاحية لتنفيذ هذا الإجراء.');
    });
  });

  group('Swagger models contract', () {
    test('GovernorateModel and AreaModel parse exact keys', () {
      final gov = GovernorateModel.fromJson({
        'id': 'c3eeb2f8-d026-4d6f-a727-f624d23f8839',
        'nameAr': 'غزة',
        'nameEn': 'Gaza',
      });
      final area = AreaModel.fromJson({
        'id': 'a1',
        'governorateId': gov.id,
        'nameAr': 'الرمال الشمالي',
        'nameEn': 'North Al-Rimal',
      });
      expect(gov.nameAr, 'غزة');
      expect(area.governorateId, gov.id);
      expect(area.nameEn, 'North Al-Rimal');
    });

    test('ListingModel parses PublicListingResponse string price & areaSqm', () {
      final page = PaginatedListings.fromJson({
        'total': 1,
        'page': 1,
        'limit': 20,
        'totalPages': 1,
        'items': [
          {
            'id': 'l-1',
            'title': 'شقة في الرمال',
            'description': 'وصف تجريبي',
            'propertyType': 'APARTMENT',
            'listingType': 'RENT',
            'price': '1200.00',
            'currency': 'USD',
            'areaSqm': '150.00',
            'rooms': 3,
            'bathrooms': 2,
            'floor': 4,
            'condition': 'NEW',
            'status': 'PUBLISHED',
            'areaId': 'a-1',
            'area': {
              'id': 'a-1',
              'nameAr': 'الرمال',
              'nameEn': 'Al-Rimal',
              'governorateId': 'g-1',
              'governorate': {
                'id': 'g-1',
                'nameAr': 'غزة',
                'nameEn': 'Gaza',
              },
            },
            'images': [
              {'id': 'i-2', 'url': 'https://example.com/2.jpg', 'position': 2},
              {'id': 'i-1', 'url': 'https://example.com/1.jpg', 'position': 0},
            ],
            'createdAt': '2026-12-01T10:00:00.000Z',
            'updatedAt': '2026-12-02T10:00:00.000Z',
          },
        ],
      });

      expect(page.total, 1);
      final item = page.items.single;
      expect(item.price, '1200.00');
      expect(item.formattedPrice, '1200 دولار');
      expect(item.formattedArea, '150 م²');
      expect(item.locationText, 'غزة - الرمال');
      // Sorted by position so first is main image
      expect(item.mainImageUrl, 'https://example.com/1.jpg');
    });

    test('ListingFilters matches Swagger query params', () {
      const filters = ListingFilters(
        q: '  الرمال ',
        governorateId: 'g-1',
        propertyType: 'APARTMENT',
        listingType: 'SALE',
        currency: 'USD',
        minPrice: 100,
        maxPrice: 500,
        sort: 'PRICE_ASC',
      );
      final params = filters.toQueryParameters(page: 2, limit: 10);
      expect(params, {
        'page': 2,
        'limit': 10,
        'sort': 'PRICE_ASC',
        'q': 'الرمال',
        'governorateId': 'g-1',
        'propertyType': 'APARTMENT',
        'listingType': 'SALE',
        'currency': 'USD',
        'minPrice': 100,
        'maxPrice': 500,
      });
    });

    test('ListingUpsertPayload serializes numeric price & areaSqm', () {
      const payload = ListingUpsertPayload(
        title: 'منزل عائلي',
        description: 'واسع ومميز',
        propertyType: 'HOUSE',
        listingType: 'SALE',
        price: 85000,
        currency: 'USD',
        areaSqm: 220.5,
        areaId: 'a-1',
        detailedAddress: 'شارع الوحدة',
        rooms: 4,
      );
      final json = payload.toJson(includeNullables: false);
      expect(json['price'], isA<num>());
      expect(json['areaSqm'], isA<num>());
      expect(json.containsKey('bathrooms'), isFalse);
      expect(json['rooms'], 4);
    });

    test('PaginatedInquiries parses list & paginated map', () {
      final res = PaginatedInquiries.fromJson({
        'total': 1,
        'page': 1,
        'limit': 20,
        'totalPages': 1,
        'items': [
          {
            'id': 'q-1',
            'listingId': 'l-1',
            'question': 'هل السعر قابل للتفاوض؟',
            'answer': 'نعم، تواصل معنا.',
            'createdAt': '2026-12-01T12:00:00.000Z',
          },
        ],
      });
      expect(res.items.single.isAnswered, isTrue);
      expect(res.items.single.answer, 'نعم، تواصل معنا.');
    });
  });

  group('ApiConstants exact Swagger paths', () {
    test('match Swagger routes', () {
      expect(ApiConstants.governorates, '/api/locations/governorates');
      expect(
        ApiConstants.governorateAreas('abc'),
        '/api/locations/governorates/abc/areas',
      );
      expect(ApiConstants.favoriteItem('123'), '/api/favorites/123');
      expect(ApiConstants.listingInquiries('123'), '/api/listings/123/inquiries');
      expect(ApiConstants.answerInquiry('9'), '/api/inquiries/9/answer');
      expect(ApiConstants.ownerListingSubmit('5'), '/api/owner/listings/5/submit');
      expect(
        ApiConstants.adminApproveListing('5'),
        '/api/admin/listings/5/approve',
      );
      expect(
        ApiConstants.adminRejectListing('5'),
        '/api/admin/listings/5/reject',
      );
    });
  });
}
