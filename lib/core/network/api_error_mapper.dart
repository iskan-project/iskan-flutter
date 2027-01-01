  import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiErrorMapper {
  ApiErrorMapper._();

  static String map(Object error) {
    if (error is DioException) {
      return mapDioError(error);
    }
    return 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى.';
  }

  static String mapDioError(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;

    final backendMessage = _extractMessage(data);
    if (backendMessage != null) {
      return backendMessage;
    }

    switch (status) {
      case 400:
        return 'بيانات غير صالحة أو حقول ناقصة.';
      case 401:
        return 'بيانات الدخول غير صحيحة أو انتهت الجلسة.';
      case 403:
        return 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';
      case 404:
        return 'العنصر المطلوب غير موجود.';
      case 409:
        return 'تعارض في البيانات أو حالة العنصر لا تسمح بهذا الإجراء.';
      case 429:
        return 'محاولات كثيرة جداً، يرجى الانتظار قليلاً ثم المحاولة مرة أخرى.';
      case 503:
        return 'الخدمة غير متاحة حالياً، يرجى المحاولة لاحقاً.';
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'انتهت مهلة الاتصال بالسيرفر، حاول مرة أخرى.';
    }
    if (e.type == DioExceptionType.connectionError) {
      if (kIsWeb) {
        if (kDebugMode) {
          debugPrint(
            '[CORS / Network] Request blocked or unreachable: ${e.requestOptions.uri}',
          );
        }
        return 'تعذر الاتصال بالسيرفر من المتصفح. تحقق من الإنترنت أو إعدادات CORS في الخادم.';
      }
      return 'تعذر الاتصال بالسيرفر، تحقق من اتصال الإنترنت.';
    }
    if (e.type == DioExceptionType.cancel) {
      return 'تم إلغاء الطلب.';
    }

    return 'تعذر إتمام الطلب (رمز الحالة: ${status ?? 'غير معروف'}).';
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is List && msg.isNotEmpty) {
        final joined = msg
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .join('\n');
        if (joined.isNotEmpty) return joined;
      }
      if (msg is String && msg.trim().isNotEmpty) {
        return msg.trim();
      }
    } else if (data is String && data.trim().isNotEmpty && data.length < 300) {
      return data.trim();
    }
    return null;
  }
}
