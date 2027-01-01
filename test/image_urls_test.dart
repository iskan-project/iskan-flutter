import 'package:flutter_test/flutter_test.dart';
import 'package:iskan_project/core/utils/image_urls.dart';

void main() {
  group('iskanImageUrl', () {
    test('injects w_, q_auto, f_auto after /image/upload/ on Cloudinary URLs', () {
      const raw =
          'https://res.cloudinary.com/demo/image/upload/v123456/iskan/room.jpg';
      expect(
        iskanImageUrl(raw, width: 600),
        'https://res.cloudinary.com/demo/image/upload/w_600,q_auto,f_auto/v123456/iskan/room.jpg',
      );
    });

    test('leaves already-transformed Cloudinary URLs unchanged', () {
      const raw =
          'https://res.cloudinary.com/demo/image/upload/w_400,q_auto/v1/room.jpg';
      expect(iskanImageUrl(raw, width: 600), raw);

      const raw2 =
          'https://res.cloudinary.com/demo/image/upload/c_fill,f_auto/v1/room.jpg';
      expect(iskanImageUrl(raw2, width: 600), raw2);
    });

    test('leaves non-Cloudinary URLs unchanged', () {
      const raw = 'https://example.com/image/upload/photo.jpg';
      expect(iskanImageUrl(raw, width: 600), raw);
    });

    test('falls back to original URL on malformed or empty input', () {
      expect(iskanImageUrl('', width: 600), '');
      expect(iskanImageUrl('not-a-url', width: 600), 'not-a-url');
      expect(
        iskanImageUrl('https://res.cloudinary.com/demo/image/upload/', width: 600),
        'https://res.cloudinary.com/demo/image/upload/',
      );
      const raw = 'https://res.cloudinary.com/demo/image/upload/v1/a.jpg';
      expect(iskanImageUrl(raw, width: 0), raw);
    });
  });
}
