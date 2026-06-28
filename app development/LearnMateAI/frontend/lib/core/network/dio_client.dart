import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Riverpod Provider for Dio client
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      // Configure local backend endpoints. 
      // 10.0.2.2 is the special gateway to access the host loopback for Android Emulators.
      baseUrl: kIsWeb
          ? 'http://localhost:8000'
          : (Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://localhost:8000'),
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Add Request/Response Logging Interceptor
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        debugPrint('--> ${options.method} ${options.uri}');
        debugPrint('Headers: ${options.headers}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        debugPrint('<-- ${response.statusCode} ${response.requestOptions.uri}');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        debugPrint('<-- ERROR ${e.response?.statusCode} ${e.requestOptions.uri}');
        debugPrint('Error Message: ${e.message}');
        return handler.next(e);
      },
    ),
  );

  return dio;
});
