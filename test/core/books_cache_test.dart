import 'dart:io';

import 'package:bookly_app/Features/home/data/repos/home_repo_impl.dart';
import 'package:bookly_app/core/cache/books_cache.dart';
import 'package:bookly_app/core/utils/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

class _FakeApi extends ApiServices {
  _FakeApi() : super(Dio());

  Map<String, dynamic>? response;
  bool offline = false;

  @override
  Future<Map<String, dynamic>> get({
    required String endPoint,
    Map<String, Object>? queryParameters,
  }) async {
    if (offline) {
      throw DioException(
        requestOptions: RequestOptions(path: endPoint),
        type: DioExceptionType.connectionError,
      );
    }
    return response ?? const <String, dynamic>{};
  }
}

Map<String, dynamic> _volume(String title) => {
      'id': title,
      'volumeInfo': {'title': title},
    };

void main() {
  late Directory dir;
  late BooksCache cache;
  late _FakeApi api;
  late HomeRepoImpl repo;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('bookly_hive_');
    Hive.init(dir.path);
    cache = await BooksCache.open();
    api = _FakeApi();
    repo = HomeRepoImpl(api, cache: cache);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('a successful fetch is written to the Hive cache', () async {
    api.response = {
      'items': [_volume('Dune')],
    };
    await repo.fetchFeaturedBooks();
    expect(cache.read(BooksCache.featuredKey)!.single['id'], 'Dune');
  });

  test('offline featured fetch falls back to the cached books', () async {
    api.response = {
      'items': [_volume('Dune'), _volume('Emma')],
    };
    await repo.fetchFeaturedBooks();

    api.offline = true;
    final result = await repo.fetchFeaturedBooks();

    final titles = result.fold(
      (_) => <String>[],
      (books) => books.map((b) => b.volumeInfo.title!).toList(),
    );
    expect(titles, ['Dune', 'Emma']);
  });

  test('offline newest fetch falls back to the cached books', () async {
    api.response = {
      'items': [_volume('Ulysses')],
    };
    await repo.fetchNewestBooks();
    api.offline = true;
    final result = await repo.fetchNewestBooks();
    expect(result.isRight(), isTrue);
  });

  test('offline with an empty cache still reports the failure', () async {
    api.offline = true;
    final result = await repo.fetchFeaturedBooks();
    expect(result.isLeft(), isTrue);
  });

  test('the cache survives closing and reopening the box', () async {
    await cache.save(BooksCache.newestKey, [_volume('Persisted')]);
    await Hive.close();
    Hive.init(dir.path);
    final reopened = await BooksCache.open();
    expect(reopened.read(BooksCache.newestKey)!.single['id'], 'Persisted');
  });

  test('a corrupt cache entry is ignored', () async {
    final box = Hive.box<String>(BooksCache.boxName);
    await box.put(BooksCache.featuredKey, 'not json');
    expect(cache.read(BooksCache.featuredKey), isNull);
  });
}
