import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'core/config/env_service.dart';
import 'core/network/dio_client.dart';
import 'features/auth/data/data_sources/auth_api_service.dart';
import 'features/auth/data/data_sources/auth_interceptor.dart';
import 'features/auth/data/data_sources/token_storage_service.dart';
import 'features/auth/data/repositories/dummy_json_auth_repository.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/products/data/data_sources/product_service.dart';
import 'features/products/data/repositories/dummy_json_product_repository.dart';
import 'features/products/domain/product_repository.dart';
import 'features/products/presentation/product_detail_provider.dart';
import 'features/products/presentation/product_provider.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerSingleton<EnvService>(await EnvService.load());
  getIt.registerLazySingleton<Dio>(
    createDioClient,
    instanceName: authDioInstanceName,
    dispose: (dio) => dio.close(force: true),
  );
  getIt.registerLazySingleton<AuthInterceptor>(AuthInterceptor.new);
  getIt.registerLazySingleton<Dio>(
    () => createDioClient()..interceptors.add(getIt<AuthInterceptor>()),
    instanceName: authenticatedDioInstanceName,
    dispose: (dio) => dio.close(force: true),
  );
  getIt.registerLazySingleton<AuthApiService>(AuthApiService.new);
  getIt.registerSingleton<FlutterSecureStorage>(
    const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.unlocked_this_device,
      ),
    ),
  );
  getIt.registerLazySingleton<TokenStorageService>(TokenStorageService.new);
  getIt.registerLazySingleton<AuthRepository>(DummyJsonAuthRepository.new);
  getIt.registerLazySingleton<ProductService>(ProductService.new);
  getIt.registerLazySingleton<ProductRepository>(
    DummyJsonProductRepository.new,
  );
  getIt.registerFactory<AuthProvider>(AuthProvider.new);
  getIt.registerFactory<ProductProvider>(ProductProvider.new);
  getIt.registerFactory<ProductDetailProvider>(ProductDetailProvider.new);
}
