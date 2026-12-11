import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvService {
  const EnvService._(this.apiBaseUri);

  final Uri apiBaseUri;

  static Future<EnvService> load() async {
    final env = DotEnv();
    await env.load(
      fileName: 'assets/config/.env.default',
      overrideWithFiles: ['assets/config/.env'],
      isOptional: true,
    );

    final url = env.maybeGet('API_BASE_URL')?.trim() ?? '';
    if (url.isEmpty) {
      return EnvService._(Uri.parse('https://dummyjson.com'));
    }

    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw StateError('API_BASE_URL must be an absolute HTTP or HTTPS URL.');
    }

    return EnvService._(uri.normalizePath());
  }
}
