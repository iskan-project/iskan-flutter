import 'package:flutter/foundation.dart';

/// Builds a Cloudinary-transformed URL for faster loading.
/// Falls back cleanly to the original [url] for non-Cloudinary, malformed, or
/// already-transformed URLs so image loading never breaks.
String iskanImageUrl(String url, {required int width}) {
  final trimmed = url.trim();
  if (trimmed.isEmpty || width <= 0) return url;

  try {
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return url;
    }

    // Only rewrite Cloudinary delivery URLs.
    if (!uri.host.toLowerCase().contains('cloudinary.com')) {
      return url;
    }

    const marker = '/image/upload/';
    final i = trimmed.indexOf(marker);
    if (i < 0) return url;

    final head = trimmed.substring(0, i + marker.length);
    final tail = trimmed.substring(i + marker.length);
    if (tail.isEmpty) return url;

    // Inspect the first path segment after `/image/upload/` to avoid stacking
    // transformations or corrupting unexpected URL segments.
    final firstSlash = tail.indexOf('/');
    final firstSegment = firstSlash >= 0 ? tail.substring(0, firstSlash) : tail;
    if (firstSegment.startsWith('w_') ||
        firstSegment.startsWith('h_') ||
        firstSegment.startsWith('c_') ||
        firstSegment.startsWith('q_') ||
        firstSegment.startsWith('f_') ||
        firstSegment.contains(',w_') ||
        firstSegment.contains(',f_auto') ||
        firstSegment.contains('f_auto') ||
        firstSegment.contains('q_auto')) {
      return url;
    }

    final transformed = '${head}w_$width,q_auto,f_auto/$tail';
    // Verify the rewritten URL still parses validly before returning it.
    final check = Uri.tryParse(transformed);
    if (check == null || !check.hasScheme || check.host.isEmpty) {
      return url;
    }
    return transformed;
  } catch (e) {
    if (kDebugMode) {
      debugPrint('[iskanImageUrl] fallback to original URL due to error: $e');
    }
    return url;
  }
}
