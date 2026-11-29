import 'package:bookly_app/Features/Search/data/repos/search_repo.dart';
import 'package:bookly_app/Features/home/data/repos/home_repo.dart';
import 'package:bookly_app/core/errors/failures.dart';
import 'package:bookly_app/core/models/book_model/book_model.dart';
import 'package:bookly_app/core/models/book_model/volume_info.dart';
import 'package:dartz/dartz.dart';

BookModel buildBook(String title) =>
    BookModel(volumeInfo: VolumeInfo(title: title));

List<BookModel> buildBooks(List<String> titles) =>
    titles.map(buildBook).toList();

class FakeSearchRepo implements SearchRepo {
  FakeSearchRepo(this.onSearch);

  final Future<Either<Failure, List<BookModel>>> Function(String query)
      onSearch;
  final List<String> queries = [];

  @override
  Future<Either<Failure, List<BookModel>>> fetchSearchResults(
      {required String search}) {
    queries.add(search);
    return onSearch(search);
  }
}

class FakeHomeRepo implements HomeRepo {
  FakeHomeRepo({
    this.featuredResult,
    this.newestResult,
    this.similarResult,
  });

  final Either<Failure, List<BookModel>>? featuredResult;
  final Either<Failure, List<BookModel>>? newestResult;
  final Either<Failure, List<BookModel>>? similarResult;
  final List<String> similarCategories = [];

  @override
  Future<Either<Failure, List<BookModel>>> fetchFeaturedBooks() async =>
      featuredResult ?? right(buildBooks(const ['Featured']));

  @override
  Future<Either<Failure, List<BookModel>>> fetchNewestBooks() async =>
      newestResult ?? right(buildBooks(const ['Newest']));

  @override
  Future<Either<Failure, List<BookModel>>> fetchSimilarBooks(
      {required String category}) async {
    similarCategories.add(category);
    return similarResult ?? right(buildBooks(const ['Similar']));
  }
}
