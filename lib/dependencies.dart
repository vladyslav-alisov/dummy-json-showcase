import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'core/network/dio_client.dart';
import 'features/auth/data/data_sources/auth_api_service.dart';
import 'features/auth/data/repositories/unavailable_auth_repository.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/login_controller.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerLazySingleton<Dio>(
    createDioClient,
    dispose: (dio) => dio.close(force: true),
  );
  getIt.registerLazySingleton<AuthApiService>(AuthApiService.new);
  getIt.registerSingleton<AuthRepository>(const UnavailableAuthRepository());
  getIt.registerFactory<LoginController>(
    () => LoginController(getIt<AuthRepository>()),
  );
}
