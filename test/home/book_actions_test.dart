import 'package:bookly_app/Features/home/presentation/views/widgets/book_actions.dart';
import 'package:bookly_app/core/models/book_model/book_model.dart';
import 'package:bookly_app/core/models/book_model/volume_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('preview button shows a Font Awesome icon', (tester) async {
    final book = BookModel(
      volumeInfo: VolumeInfo(title: 'Dune', previewLink: 'https://example.com'),
    );
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: BookActions(book: book))),
    );
    expect(find.text('preview'), findsOneWidget);
    expect(find.byType(FaIcon), findsOneWidget);
  });

  testWidgets('without a preview link the label says so', (tester) async {
    final book = BookModel(volumeInfo: VolumeInfo(title: 'Dune'));
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: BookActions(book: book))),
    );
    expect(find.text('preview unavailable'), findsOneWidget);
  });
}
