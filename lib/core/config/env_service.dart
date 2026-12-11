import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvService {
  const EnvService._(this.apiBaseUri);

  final Uri apiBaseUri;

  static Future<EnvService> load() async {
    final env = DotEnv();
    await env.load(fileName: '.env');

    final url = env.maybeGet('API_BASE_URL')?.trim() ?? '';
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw StateError(
        'API_BASE_URL in .env must be an absolute HTTP or HTTPS URL.',
      );
    }

    return EnvService._(uri.normalizePath());
  }
}
