import 'dart:convert';

import 'package:hive/hive.dart';

/// Keeps the last successful home feeds on disk (Hive) so the home screen can
/// still show books when the network is down. Stores the raw `items` JSON
/// from the Google Books API, so it does not depend on the model classes.
class BooksCache {
  BooksCache(this._box);

  static const boxName = 'books_cache';
  static const featuredKey = 'featured';
  static const newestKey = 'newest';

  final Box<String> _box;

  static Future<BooksCache> open() async =>
      BooksCache(await Hive.openBox<String>(boxName));

  Future<void> save(String key, List<dynamic> items) =>
      _box.put(key, jsonEncode(items));

  /// Cached items for [key], or null when nothing usable is stored.
  List<Map<String, dynamic>>? read(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return null;
    }
  }
}
