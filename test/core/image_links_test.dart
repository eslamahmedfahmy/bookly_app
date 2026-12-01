import 'package:bookly_app/core/models/book_model/image_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a response that only has a thumbnail', () {
    final links = ImageLinks.fromJson({'thumbnail': 'https://x/y.png'});
    expect(links.thumbnail, 'https://x/y.png');
    expect(links.smallThumbnail, isNull);
  });

  test('parses an empty imageLinks object', () {
    expect(ImageLinks.fromJson({}).thumbnail, isNull);
  });
}
