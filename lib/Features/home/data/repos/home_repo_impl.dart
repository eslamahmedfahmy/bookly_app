import 'package:bookly_app/Features/home/data/repos/home_repo.dart';
import 'package:bookly_app/core/cache/books_cache.dart';
import 'package:bookly_app/core/errors/failures.dart';
import 'package:bookly_app/core/models/book_model/book_model.dart';
import 'package:bookly_app/core/utils/api_service.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class HomeRepoImpl implements HomeRepo {
  final ApiServices apiServices;
  final BooksCache? cache;

  HomeRepoImpl(this.apiServices, {this.cache});

  /// Parses cached items for [key], or null when there is no cache.
  List<BookModel>? _fromCache(String key) {
    final items = cache?.read(key);
    if (items == null || items.isEmpty) return null;
    return items.map(BookModel.fromJson).toList();
  }

  @override
  Future<Either<Failure, List<BookModel>>> fetchNewestBooks() async {
    try {
      var data = await apiServices.get(
        endPoint: 'volumes',
        queryParameters: {
          'q': 'subject:Success',
          'filter': 'free-ebooks',
          'orderBy': 'newest',
          'maxResults': 40,
        },
      );
      List<BookModel> newestBooks = [];
      for (var item in data['items'] ?? []) {
        newestBooks.add(BookModel.fromJson(item));
      }
      if (newestBooks.isNotEmpty) {
        await cache?.save(BooksCache.newestKey, data['items'] as List);
      }
      return right(newestBooks);
    } catch (e) {
      final cached = _fromCache(BooksCache.newestKey);
      if (cached != null) return right(cached);
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      } else {
        return left(ServerFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, List<BookModel>>> fetchFeaturedBooks() async {
    try {
      var data = await apiServices.get(
        endPoint: 'volumes',
        queryParameters: {
          'q': 'subject:Self-Help',
          'filter': 'free-ebooks',
          'orderBy': 'relevance',
          'maxResults': 40,
        },
      );
      List<BookModel> featuredBooks = [];
      for (var item in data['items'] ?? []) {
        featuredBooks.add(BookModel.fromJson(item));
      }
      if (featuredBooks.isNotEmpty) {
        await cache?.save(BooksCache.featuredKey, data['items'] as List);
      }
      return right(featuredBooks);
    } catch (e) {
      final cached = _fromCache(BooksCache.featuredKey);
      if (cached != null) return right(cached);
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      } else {
        return left(ServerFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, List<BookModel>>> fetchSimilarBooks(
      {required String category}) async {
    try {
      var data = await apiServices.get(
        endPoint: 'volumes',
        queryParameters: {
          'q': 'subject:$category',
          'filter': 'free-ebooks',
          'orderBy': 'relevance',
          'maxResults': 40,
        },
      );
      final similarBooks = <BookModel>[];
      for (final item in data['items'] ?? []) {
        similarBooks.add(BookModel.fromJson(item));
      }
      return right(similarBooks);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      } else {
        return left(ServerFailure(e.toString()));
      }
    }
  }
}
