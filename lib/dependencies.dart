import 'package:get_it/get_it.dart';

import 'features/auth/data/unavailable_auth_repository.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/login_controller.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerSingleton<AuthRepository>(const UnavailableAuthRepository());
  getIt.registerFactory<LoginController>(
    () => LoginController(getIt<AuthRepository>()),
  );
}
