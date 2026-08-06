/// API 路径与配置常量
class ApiConstants {
  ApiConstants._();

  // 后端基础地址（通过 dart-define 切换，默认生产）
  // 开发: flutter run --dart-define=API_BASE_URL=http://localhost:3000
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ink-realm-api.example.com',
  );

  // Auth
  static const String login = '/v1/auth/login';
  static const String settings = '/v1/user/settings';
  static const String wipe = '/v1/user/wipe';

  // Data
  static const String pnl = '/v1/data/pnl';
  static const String artParams = '/v1/data/art-params';

  // Zen Master
  static const String zenChat = '/v1/zen/chat';
  static const String zenQuote = '/v1/zen/quote';
  static const String zenStream = '/v1/zen/stream';

  // Media
  static const String audio = '/v1/media/audio';
  static const String poster = '/v1/media/poster';
  static const String archive = '/v1/media/archive';
  static const String calming = '/v1/media/calming';
  static const String calligraphy = '/v1/media/calligraphy';

  // Analytics
  static const String launch = '/v1/analytics/launch';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
