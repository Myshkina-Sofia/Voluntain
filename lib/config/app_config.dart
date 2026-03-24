class AppConfig {
  // Public base URL where backend/api is deployed. Override via --dart-define.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://example.com/api',
  );

  // Database connection info.
  // NOTE: For this project stage we keep defaults for direct MySQL access.
  static const String dbHost = String.fromEnvironment(
    'DB_HOST',
    defaultValue: '37.140.192.94',
  );
  static const int dbPort = int.fromEnvironment('DB_PORT', defaultValue: 3310);
  static const String dbName = String.fromEnvironment(
    'DB_NAME',
    defaultValue: 'u3448859_MyDB',
  );
  static const String dbUser = String.fromEnvironment(
    'DB_USER',
    defaultValue: 'u3448859',
  );
  static const String dbPassword = String.fromEnvironment(
    'DB_PASSWORD',
    defaultValue: '2wk-696-uTp-xA8',
  );
}
