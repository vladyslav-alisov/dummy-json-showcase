import 'package:dio/dio.dart';

const authDioInstanceName = 'auth';
const authenticatedDioInstanceName = 'authenticated';
const dummyJsonBaseUrl = 'https://dummyjson.com';

Dio createDioClient() {
  return Dio(
    BaseOptions(
      baseUrl: dummyJsonBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  );
}
