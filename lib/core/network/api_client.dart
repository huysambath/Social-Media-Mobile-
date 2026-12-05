import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/storage/secure_storage.dart';

class ApiClient {
  ApiClient({Dio? dio, SecureStorage? storage}) {
    this.dio = dio ?? _createDio();
    _storage = storage ?? SecureStorage();
  }

  late final Dio dio;
  late final SecureStorage _storage;

  // Creates the default HTTP client used by the app.
  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        headers: {'Content-Type': 'application/json'},
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    // In debug builds, say where every call went and why it failed. Without
    // this a phone that cannot reach the Mac just shows an empty screen.
    if (kDebugMode) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            debugPrint('API -> ${options.method} ${options.uri}');
            handler.next(options);
          },
          onResponse: (response, handler) {
            debugPrint(
              'API <- ${response.statusCode} ${response.requestOptions.uri}',
            );
            handler.next(response);
          },
          onError: (error, handler) {
            debugPrint(
              'API !! ${error.type} ${error.requestOptions.uri}\n'
              '       ${error.message}\n'
              '       ${error.error}',
            );
            handler.next(error);
          },
        ),
      );
    }

    return dio;
  }

  // Adds the saved login token to a request.
  Future<Options> authOptions({String? contentType}) async {
    final token = await _storage.getToken();

    return Options(
      contentType: contentType,
      headers: {
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }
}
