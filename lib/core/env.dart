/// Flavor y URL de la API.
///
/// Se inyectan al correr la app:
/// `flutter run --flavor dev --dart-define-from-file=env/dev.json`
class AppEnv {
  static const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  static const _baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  static String get baseUrl {
    final url = _baseUrl.trim();
    if (url.endsWith('/')) {
      return url.substring(0, url.length - 1);
    }
    return url;
  }

  static bool get isDev => flavor != 'prod';
}
