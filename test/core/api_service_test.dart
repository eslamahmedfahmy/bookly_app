import 'package:bookly_app/Features/Search/data/repos/search_repo_impl.dart';
import 'package:bookly_app/Features/home/data/repos/home_repo_impl.dart';
import 'package:bookly_app/core/utils/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with a canned body and remembers the options it got,
/// so the tests can assert on the URL Dio actually built.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.body);

  final String body;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('buildApiBaseOptions', () {
    test('points every request at the Google Books API', () {
      final options = buildApiBaseOptions();

      expect(options.baseUrl, 'https://www.googleapis.com/books/v1/');
      expect(options.responseType, ResponseType.json);
    });

    test('sets connect, send and receive timeouts', () {
      final options = buildApiBaseOptions();

      expect(options.connectTimeout, const Duration(seconds: 10));
      expect(options.sendTimeout, const Duration(seconds: 10));
      expect(options.receiveTimeout, const Duration(seconds: 15));
    });
  });

  group('createApiDio', () {
    test('carries the shared base options', () {
      final dio = createApiDio();

      expect(dio.options.baseUrl, kBooksApiBaseUrl);
      expect(dio.options.connectTimeout, const Duration(seconds: 10));
      expect(dio.options.receiveTimeout, const Duration(seconds: 15));
    });

    test('logs requests only in debug builds', () {
      final dio = createApiDio();

      expect(
        dio.interceptors.whereType<LogInterceptor>().length,
        kDebugMode ? 1 : 0,
      );
    });

    test('keeps the options it is given', () {
      final dio = createApiDio(
        options: BaseOptions(baseUrl: 'https://example.test/v1/'),
      );

      expect(dio.options.baseUrl, 'https://example.test/v1/');
    });
  });

  group('ApiServices.get', () {
    test('resolves a relative endpoint against the base url', () async {
      final dio = createApiDio();
      final adapter = _FakeAdapter('{"items": []}');
      dio.httpClientAdapter = adapter;

      await ApiServices(dio)
          .get(endPoint: 'volumes', queryParameters: {'q': 'flutter'});

      expect(
        adapter.lastRequest!.uri.toString(),
        'https://www.googleapis.com/books/v1/volumes?q=flutter',
      );
    });

    test('returns the decoded json body', () async {
      final dio = createApiDio();
      dio.httpClientAdapter = _FakeAdapter('{"items": [], "totalItems": 0}');

      final data = await ApiServices(dio)
          .get(endPoint: 'volumes', queryParameters: {'q': 'flutter'});

      expect(data['totalItems'], 0);
      expect(data['items'], isEmpty);
    });

    test('returns an empty map when the body has no content', () async {
      final dio = createApiDio();
      dio.httpClientAdapter = _FakeAdapter('null');

      final data = await ApiServices(dio)
          .get(endPoint: 'volumes', queryParameters: {'q': 'flutter'});

      expect(data, isEmpty);
    });
  });

  test('home feeds send the documented Google Books filter and sort', () async {
    final adapter = _FakeAdapter('{"items": []}');
    final dio = Dio(buildApiBaseOptions())..httpClientAdapter = adapter;
    final repo = HomeRepoImpl(ApiServices(dio));

    await repo.fetchNewestBooks();
    expect(adapter.lastRequest!.uri.queryParameters, {
      'q': 'subject:Success',
      'filter': 'free-ebooks',
      'orderBy': 'newest',
      'maxResults': '40',
    });

    await repo.fetchFeaturedBooks();
    expect(adapter.lastRequest!.uri.queryParameters, {
      'q': 'subject:Self-Help',
      'filter': 'free-ebooks',
      'orderBy': 'relevance',
      'maxResults': '40',
    });

    await repo.fetchSimilarBooks(category: 'Arts & Entertainment');
    expect(adapter.lastRequest!.uri.queryParameters, {
      'q': 'subject:Arts & Entertainment',
      'filter': 'free-ebooks',
      'orderBy': 'relevance',
      'maxResults': '40',
    });
  });

  test('title search preserves punctuation and Unicode in one parameter',
      () async {
    final adapter = _FakeAdapter('{"items": []}');
    final dio = Dio(buildApiBaseOptions())..httpClientAdapter = adapter;
    final repo = SearchRepoImpl(ApiServices(dio));
    const title = 'C++ & أساطير #1?';

    await repo.fetchSearchResults(search: title);

    final uri = adapter.lastRequest!.uri;
    expect(uri.path, '/books/v1/volumes');
    expect(uri.fragment, isEmpty);
    expect(uri.queryParameters, {
      'q': 'intitle:$title',
      'filter': 'free-ebooks',
    });
  });
}
