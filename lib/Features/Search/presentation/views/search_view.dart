import 'package:bookly_app/Features/Search/presentation/views/widgets/search_view_body.dart';
import 'package:material_ui/material_ui.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SearchViewBody());
  }
}