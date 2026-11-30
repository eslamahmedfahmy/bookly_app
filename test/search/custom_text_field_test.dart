import 'package:bookly_app/Features/Search/presentation/manager/cubits/search_cubit/search_cubit.dart';
import 'package:bookly_app/Features/Search/presentation/views/widgets/custom_text_field.dart';
import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('typing in the field searches once after the pause', (
    tester,
  ) async {
    final repo = FakeSearchRepo((query) async => right(buildBooks([query])));
    final cubit = SearchCubit(searchRepo: repo);

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: Scaffold(body: CustomTextfied())),
      ),
    );

    await tester.enterText(find.byType(TextField), 'c');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'clean code');
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.queries, isEmpty);

    await tester.pump(SearchCubit.debounceDuration);

    expect(repo.queries, ['clean code']);
    expect(cubit.state, isA<SearchSuccessState>());
  });
}
