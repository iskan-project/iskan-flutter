import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/auth/google_auth_service.dart';
import 'package:iskan_project/auth/login_screen.dart';
import 'package:iskan_project/core/network/dio_client.dart';
import 'package:iskan_project/core/storage/token_storage.dart';
import 'package:provider/provider.dart';

class _GoogleEvents extends GoogleAuthService {
  final events = StreamController<GoogleSignInTokenResult>.broadcast();

  @override
  Stream<GoogleSignInTokenResult> get webTokens => events.stream;

  @override
  Future<GoogleSignInTokenResult> signInAndGetIdToken() {
    throw StateError('Web credentials must not launch the native picker');
  }
}

void main() {
  late _GoogleEvents google;
  late List<RequestOptions> requests;
  const credential = GoogleSignInTokenResult(idToken: 'test-credential');

  Future<void> openLogin(WidgetTester tester, {bool newUser = false}) async {
    google = _GoogleEvents();
    addTearDown(google.events.close);
    requests = [];
    final client = DioClient(tokenStorage: TokenStorage());
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final role = options.data['role'];
          if (newUser && role == null) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response(
                  requestOptions: options,
                  statusCode: 400,
                  data: {'message': 'Role required'},
                ),
              ),
            );
            return;
          }
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'user': {'id': '1', 'role': role ?? 'OWNER'},
              },
            ),
          );
        },
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) =>
            AuthProvider(dioClient: client, googleAuthService: google),
        child: MaterialApp(
          home: const LoginScreen(),
          routes: {'/main_screen': (_) => const Scaffold(body: Text('Home'))},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Existing Google account signs in with one POST', (tester) async {
    await openLogin(tester);
    google.events.add(credential);
    google.events.add(credential);
    await tester.pumpAndSettle();
    expect(requests.single.method, 'POST');
    expect(requests.single.path, '/api/auth/google');
    expect(requests.single.data, {'idToken': credential.idToken});
    expect(find.text('Home'), findsOneWidget);
    expect(google.events.hasListener, isFalse);
  });

  Future<void> openRoleDialog(WidgetTester tester) async {
    await openLogin(tester, newUser: true);
    google.events.add(credential);
    // The sign-in spinner keeps animating behind the modal.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  for (final role in {'OWNER': 'مالك عقار', 'SEEKER': 'باحث عن سكن'}.entries) {
    testWidgets('New Google account can select ${role.key}', (tester) async {
      await openRoleDialog(tester);
      expect(requests.single.data, {'idToken': credential.idToken});
      await tester.tap(find.text(role.value));
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(requests.last.path, '/api/auth/google');
      expect(requests.last.data, {
        'idToken': credential.idToken,
        'role': role.key,
      });
      expect(find.text('Home'), findsOneWidget);
    });
  }

  testWidgets('Cancelling role selection stops registration', (tester) async {
    await openRoleDialog(tester);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(requests, hasLength(1));
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Missing Google credentials never reach the API', (tester) async {
    await openLogin(tester);
    google.events.add(const GoogleSignInTokenResult(idToken: ''));
    await tester.pumpAndSettle();
    expect(requests, isEmpty);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
