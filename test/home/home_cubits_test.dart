import 'package:bookly_app/Features/home/presentation/manger/cubit/featured_books_cubit/featured_books_cubit.dart';
import 'package:bookly_app/Features/home/presentation/manger/cubit/newest_books_cubit/newest_books_cubit.dart';
import 'package:bookly_app/Features/home/presentation/manger/cubit/similar_books_cubit/similar_books_cubit.dart';
import 'package:bookly_app/core/errors/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  group('FeaturedBooksCubit', () {
    test('emits loading then the featured books', () async {
      final cubit = FeaturedBooksCubit(
        FakeHomeRepo(featuredResult: right(buildBooks(const ['Dune']))),
      );
      final states = <String>[];
      cubit.stream.listen((state) => states.add(state.runtimeType.toString()));

      await cubit.fetchFeaturedBooks();
      await Future<void>.delayed(Duration.zero);

      expect(states, ['FeaturedBooksLoadingState', 'FeaturedBooksSuccessState']);
      expect(
        (cubit.state as FeaturedBooksSuccessState).books.single.volumeInfo.title,
        'Dune',
      );
    });

    test('emits the failure message when the request fails', () async {
      final cubit = FeaturedBooksCubit(
        FakeHomeRepo(featuredResult: left(ServerFailure('Server down'))),
      );

      await cubit.fetchFeaturedBooks();

      expect(cubit.state, isA<FeaturedBooksFailureState>());
      expect(
        (cubit.state as FeaturedBooksFailureState).errMessage,
        'Server down',
      );
    });
  });

  group('NewestBooksCubit', () {
    test('emits the newest books', () async {
      final cubit = NewestBooksCubit(
        FakeHomeRepo(newestResult: right(buildBooks(const ['Refactoring']))),
      );

      await cubit.fetchNewestBooks();

      expect(cubit.state, isA<NewestBooksSuccessState>());
      expect(
        (cubit.state as NewestBooksSuccessState).books.single.volumeInfo.title,
        'Refactoring',
      );
    });
  });

  group('SimilarBooksCubit', () {
    test('passes the category through and emits the books', () async {
      final repo = FakeHomeRepo(
        similarResult: right(buildBooks(const ['Clean Code'])),
      );
      final cubit = SimilarBooksCubit(repo);

      await cubit.fetchSimilarBooks(category: 'computers');

      expect(repo.similarCategories, ['computers']);
      expect(cubit.state, isA<SimilarBooksSuccessState>());
    });

    test('ignores a response that lands after close', () async {
      final cubit = SimilarBooksCubit(
        FakeHomeRepo(similarResult: right(buildBooks(const ['Clean Code']))),
      );
      final states = <String>[];
      cubit.stream.listen((state) => states.add(state.runtimeType.toString()));

      await cubit.close();
      await cubit.fetchSimilarBooks(category: 'computers');

      expect(states, isEmpty);
    });
  });
}
