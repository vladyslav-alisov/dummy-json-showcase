import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../config/env_service.dart';

const authDioInstanceName = 'auth';
const authenticatedDioInstanceName = 'authenticated';

Dio createDioClient() {
  final env = GetIt.instance<EnvService>();
  return Dio(
    BaseOptions(
      baseUrl: env.apiBaseUri.toString(),
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  );
}
