import 'dart:async';

import 'package:bookly_app/Features/Search/presentation/manager/cubits/search_cubit/search_cubit.dart';
import 'package:bookly_app/core/errors/failures.dart';
import 'package:bookly_app/core/models/book_model/book_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

final _settle = SearchCubit.debounceDuration + const Duration(milliseconds: 150);

void main() {
  group('SearchCubit', () {
    test('starts with the initial state', () {
      final cubit = SearchCubit(
        searchRepo: FakeSearchRepo((query) async => right(buildBooks([]))),
      );

      expect(cubit.state, isA<SearchInitialState>());
    });

    test('searches once for a burst of keystrokes', () async {
      final repo = FakeSearchRepo((query) async => right(buildBooks([query])));
      final cubit = SearchCubit(searchRepo: repo);

      cubit.search('c');
      cubit.search('cl');
      cubit.search('clean code');
      expect(repo.queries, isEmpty);

      await Future<void>.delayed(_settle);

      expect(repo.queries, ['clean code']);
      expect(cubit.state, isA<SearchSuccessState>());
      expect(
        (cubit.state as SearchSuccessState).books.single.volumeInfo.title,
        'clean code',
      );
    });

    test('trims the query before it searches', () async {
      final repo = FakeSearchRepo((query) async => right(buildBooks([query])));
      final cubit = SearchCubit(searchRepo: repo);

      cubit.search('  flutter  ');
      await Future<void>.delayed(_settle);

      expect(repo.queries, ['flutter']);
    });

    test('a blank query clears the results without calling the repo', () async {
      final repo = FakeSearchRepo((query) async => right(buildBooks([query])));
      final cubit = SearchCubit(searchRepo: repo);

      cubit.search('dart');
      await Future<void>.delayed(_settle);
      expect(cubit.state, isA<SearchSuccessState>());

      cubit.search('   ');

      expect(cubit.state, isA<SearchInitialState>());
      expect(repo.queries, ['dart']);
    });

    test('drops a slow response that lands after a newer one', () async {
      final slow = Completer<Either<Failure, List<BookModel>>>();
      final fast = Completer<Either<Failure, List<BookModel>>>();
      final repo = FakeSearchRepo(
        (query) => query == 'slow' ? slow.future : fast.future,
      );
      final cubit = SearchCubit(searchRepo: repo);

      final firstSearch = cubit.fetchSearchResults(search: 'slow');
      final secondSearch = cubit.fetchSearchResults(search: 'fast');
      fast.complete(right(buildBooks(const ['Fast result'])));
      await secondSearch;

      slow.complete(right(buildBooks(const ['Slow result'])));
      await firstSearch;

      expect(cubit.state, isA<SearchSuccessState>());
      expect(
        (cubit.state as SearchSuccessState).books.single.volumeInfo.title,
        'Fast result',
      );
    });

    test('emits the failure message when the repo fails', () async {
      final cubit = SearchCubit(
        searchRepo: FakeSearchRepo(
          (query) async => left(ServerFailure('No Internet Connection')),
        ),
      );

      cubit.search('dart');
      await Future<void>.delayed(_settle);

      expect(cubit.state, isA<SearchFailureState>());
      expect(
        (cubit.state as SearchFailureState).errMessage,
        'No Internet Connection',
      );
    });

    test('emits an empty success state when nothing matches', () async {
      final cubit = SearchCubit(
        searchRepo: FakeSearchRepo((query) async => right(buildBooks([]))),
      );

      cubit.search('zzzz');
      await Future<void>.delayed(_settle);

      expect(cubit.state, isA<SearchSuccessState>());
      expect((cubit.state as SearchSuccessState).books, isEmpty);
    });

    test('closing cancels a pending search', () async {
      final repo = FakeSearchRepo((query) async => right(buildBooks([query])));
      final cubit = SearchCubit(searchRepo: repo);

      cubit.search('dart');
      await cubit.close();
      await Future<void>.delayed(_settle);

      expect(repo.queries, isEmpty);
    });
  });
}
