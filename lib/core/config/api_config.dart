/// Central configuration for talking to the SIGVOS Laravel backend.
///
/// Defaults to the production Render deployment so Android, iOS, Web and Desktop
/// share the same live database. Override at build/run time for local testing:
/// `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api`
abstract final class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Production Render API URL (Laravel `routes/api.php`).
  static const String productionBaseUrl =
      'https://sigvos-laravel.onrender.com/api';

  /// Base URL including the `/api` prefix (Laravel `routes/api.php`).
  static String get baseUrl {
    if (_override.isNotEmpty) return _trimSlash(_override);
    return productionBaseUrl;
  }

  /// Identifies this client when Sanctum issues a personal access token.
  static const String deviceName = 'sigvos-mobile';

  /// 60s timeout to accommodate Render free-tier cold starts (~30-50s).
  static const Duration requestTimeout = Duration(seconds: 60);

  static String _trimSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
