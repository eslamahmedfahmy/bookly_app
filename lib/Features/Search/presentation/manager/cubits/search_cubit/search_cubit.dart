import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bookly_app/Features/Search/data/repos/search_repo.dart';
import 'package:bookly_app/core/models/book_model/book_model.dart';
import 'package:equatable/equatable.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit({required this.searchRepo}) : super(SearchInitialState());
  final SearchRepo searchRepo;

  /// How long the cubit waits after the last keystroke before it searches.
  static const Duration debounceDuration = Duration(milliseconds: 400);

  Timer? _debounce;
  String _latestQuery = '';
  bool _closed = false;

  @override
  Future<void> close() {
    _closed = true;
    _debounce?.cancel();
    return super.close();
  }

  /// Called on every keystroke. Waits for the typing to settle, then searches
  /// once, so the API is not called for every character.
  void search(String query) {
    if (_closed) return;
    final trimmed = query.trim();
    _latestQuery = trimmed;
    _debounce?.cancel();
    if (trimmed.isEmpty) {
      emit(SearchInitialState());
      return;
    }
    _debounce = Timer(debounceDuration, () {
      fetchSearchResults(search: trimmed);
    });
  }

  Future<void> fetchSearchResults({required String search}) async {
    if (_closed) return;
    final trimmed = search.trim();
    if (trimmed.isEmpty) {
      emit(SearchInitialState());
      return;
    }
    _latestQuery = trimmed;
    emit(SearchLoadingState());
    final results = await searchRepo.fetchSearchResults(search: trimmed);
    // A newer query was typed while this one was in flight, so drop the answer.
    if (_closed || trimmed != _latestQuery) return;
    results.fold(
      (failure) => emit(SearchFailureState(failure.errorMessage)),
      (books) => emit(SearchSuccessState(books)),
    );
  }
}
