# Bookly

A Flutter book discovery app powered by the Google Books API: browse featured and newest books, search, and open book details.

## Features

- Home feed with featured and newest free ebooks (Google Books API)
- Search free ebooks by title
- Book details with link out to preview
- Lottie / shimmer loading states, native splash
- Local caching with Hive: the last featured and newest feeds are shown when the network is down (similar books and search are not cached)

[![Flutter CI](https://github.com/eslamahmedfahmy/bookly_app/actions/workflows/flutter.yml/badge.svg)](https://github.com/eslamahmedfahmy/bookly_app/actions/workflows/flutter.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## Screenshots

| Loading | Home | Book details |
| --- | --- | --- |
| ![Loading](screenshots/splash.png) | ![Home](screenshots/home.png) | ![Book details](screenshots/details.png) |
| ![Similar books](screenshots/details_similar.png) | ![Search](screenshots/search.png) | ![Search results](screenshots/search_results.png) |

## Tech stack

| Area | Technology |
| --- | --- |
| Framework | Flutter, Dart |
| State management | Bloc / Cubit |
| Networking | Dio (Google Books API) |
| Error handling | dartz, equatable |
| DI | get_it |
| Navigation | go_router |
| Storage | Hive |
| UI | lottie, shimmer, flutter_svg, google_fonts, url_launcher |

## Project structure

```
lib/
├── core/
├── Features/
│   ├── home/
│   └── Search/
├── constants.dart
└── main.dart
```

## Getting started

```bash
git clone https://github.com/eslamahmedfahmy/bookly_app.git
cd bookly_app
flutter pub get
flutter run
```

The app calls the public Google Books API without an API key (base URL in `lib/core/utils/api_service.dart`), so heavy use can hit the anonymous quota.

## Tests

```bash
flutter test
flutter analyze
```

Tests cover request URLs, offline cache fallback, home and search cubits, and the search UI. The URL tests use a fake HTTP adapter, not the live Google Books API. CI also checks web and Android debug builds.

## Author

**Eslam Fahmy** · [LinkedIn](https://www.linkedin.com/in/eslam-ahmed-fahmy-340220202)

## License

[MIT](LICENSE)
