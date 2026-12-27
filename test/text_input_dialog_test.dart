import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/auth/auth_service.dart';
import 'package:iskan_project/core/storage/token_storage.dart';
import 'package:iskan_project/models/inquiry_model.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/models/user_model.dart';
import 'package:iskan_project/providers/favorites_provider.dart';
import 'package:iskan_project/providers/inquiries_provider.dart';
import 'package:iskan_project/providers/listings_provider.dart';
import 'package:iskan_project/screens/app/listing_details_screen.dart';
import 'package:iskan_project/services/inquiries_service.dart';
import 'package:iskan_project/services/listings_service.dart';

class _FakeTokenStorage extends TokenStorage {
  @override
  Future<String?> getAccessToken() async => 'fake-token';

  @override
  Future<String?> getRefreshToken() async => 'fake-refresh';

  @override
  Future<void> saveAccessToken(String accessToken) async {}

  @override
  Future<void> saveRefreshToken(String refreshToken) async {}

  @override
  Future<void> clearTokens() async {}
}

class _FakeAuthService extends AuthService {
  _FakeAuthService() : super(tokenStorage: _FakeTokenStorage());

  @override
  Future<UserModel> getMe() async => const UserModel(
        id: 'u-1',
        fullName: 'مستخدم اختبار',
        email: 'test@example.com',
        role: 'SEEKER',
        isEmailVerified: true,
      );
}

class _FakeListingsService extends ListingsService {
  @override
  Future<ListingModel> getListingDetails(String id) async => _sampleListing;
}

class _FakeInquiriesService extends InquiriesService {
  final DioException? errorToThrow;

  _FakeInquiriesService({this.errorToThrow});

  @override
  Future<InquiryModel?> askQuestion({
    required String listingId,
    required String question,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return InquiryModel(
      id: 'inq-1',
      listingId: listingId,
      question: question,
    );
  }
}

const _sampleListing = ListingModel(
  id: 'listing-1',
  title: 'شقة تجريبية',
  description: 'وصف الشقة التجريبية',
  propertyType: 'APARTMENT',
  listingType: 'RENT',
  price: '1200.00',
  currency: 'USD',
  areaSqm: '120.00',
  status: 'PUBLISHED',
  areaId: 'area-1',
);

Widget _buildTestApp({required InquiriesService inquiriesService}) {
  final authProvider = AuthProvider(
    authService: _FakeAuthService(),
    tokenStorage: _FakeTokenStorage(),
  );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: authProvider),
      ChangeNotifierProvider(
        create: (_) => ListingsProvider(service: _FakeListingsService()),
      ),
      ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ChangeNotifierProvider(
        create: (_) => InquiriesProvider(service: inquiriesService),
      ),
    ],
    child: MaterialApp(
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const ListingDetailsScreen(
        listingId: 'listing-1',
        initialListing: _sampleListing,
      ),
    ),
  );
}

void main() {
  testWidgets(
    'Inquiry dialog submit success disposes controller cleanly without crash',
    (tester) async {
      final app = _buildTestApp(inquiriesService: _FakeInquiriesService());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Authenticate fake user via restoreSession
      final ctx = tester.element(find.byType(ListingDetailsScreen));
      await ctx.read<AuthProvider>().restoreSession();
      await tester.pumpAndSettle();

      // Open inquiry dialog
      await tester.tap(find.text('إرسال استفسار'));
      await tester.pumpAndSettle();
      expect(find.text('إرسال استفسار للمالك'), findsOneWidget);

      // Type question & submit
      await tester.enterText(find.byType(TextFormField), 'هل السعر شامل الخدمات؟');
      await tester.tap(find.text('إرسال'));
      await tester.pumpAndSettle();

      // Dialog closed cleanly, no controller error, success snackbar shown
      expect(find.text('إرسال استفسار للمالك'), findsNothing);
      expect(find.text('تم إرسال استفسارك بنجاح.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Inquiry dialog handles 403 error cleanly without controller or tree crash',
    (tester) async {
      final err403 = DioException(
        requestOptions: RequestOptions(path: '/api/listings/listing-1/inquiries'),
        response: Response(
          requestOptions: RequestOptions(path: '/api/listings/listing-1/inquiries'),
          statusCode: 403,
          data: {'statusCode': 403, 'message': 'Forbidden'},
        ),
        type: DioExceptionType.badResponse,
      );
      final app = _buildTestApp(
        inquiriesService: _FakeInquiriesService(errorToThrow: err403),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(ListingDetailsScreen));
      await ctx.read<AuthProvider>().restoreSession();
      await tester.pumpAndSettle();

      await tester.tap(find.text('إرسال استفسار'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'سؤال مرفوض الصلاحية');
      await tester.tap(find.text('إرسال'));
      await tester.pumpAndSettle();

      expect(find.text('إرسال استفسار للمالك'), findsNothing);
      expect(find.text('Forbidden'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Inquiry dialog cancel disposes controller cleanly without crash',
    (tester) async {
      final app = _buildTestApp(inquiriesService: _FakeInquiriesService());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(ListingDetailsScreen));
      await ctx.read<AuthProvider>().restoreSession();
      await tester.pumpAndSettle();

      await tester.tap(find.text('إرسال استفسار'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'نص قبل الإلغاء');
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();

      expect(find.text('إرسال استفسار للمالك'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
