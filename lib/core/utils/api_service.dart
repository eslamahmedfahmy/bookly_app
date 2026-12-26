import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Google Books API root. Endpoints passed to [ApiServices.get] are relative
/// to this URL, for example `volumes`.
const String kBooksApiBaseUrl = 'https://www.googleapis.com/books/v1/';

/// Shared Dio configuration: one base URL for every request, plus connect,
/// send and receive timeouts so a dead network fails fast instead of hanging.
BaseOptions buildApiBaseOptions() {
  return BaseOptions(
    baseUrl: kBooksApiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    sendTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    responseType: ResponseType.json,
  );
}

/// Builds the app's [Dio] instance. Requests are logged in debug builds only,
/// so release builds stay quiet.
Dio createApiDio({BaseOptions? options}) {
  final dio = Dio(options ?? buildApiBaseOptions());
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: false),
    );
  }
  return dio;
}

class ApiServices {
  final Dio dio;

  ApiServices(this.dio);

  Future<Map<String, dynamic>> get({
    required String endPoint,
    Map<String, Object>? queryParameters,
  }) async {
    final response = await dio.get<Map<String, dynamic>>(
      endPoint,
      queryParameters: queryParameters,
    );
    return response.data ?? const <String, dynamic>{};
  }
}
