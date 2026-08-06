import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/pnl_data.dart';
import '../models/art_params.dart';

class ApiService {
  final http.Client _client;
  String? _deviceToken;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  String get _baseUrl => ApiConstants.baseUrl;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_deviceToken != null) 'Authorization': 'Bearer $_deviceToken',
      };

  /// 匿名登录
  Future<bool> login(String deviceId) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl${ApiConstants.login}'),
        headers: _headers,
        body: jsonEncode({'deviceId': deviceId}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _deviceToken = data['token'] as String?;
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// 提交盈亏数据
  Future<bool> submitPnl(PnlData pnl) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl${ApiConstants.pnl}'),
        headers: _headers,
        body: jsonEncode(pnl.toJson()),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// 获取艺术渲染参数
  Future<ArtParams?> getArtParams() async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl${ApiConstants.artParams}'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        return ArtParams.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
      }
    } catch (_) {}
    return null;
  }

  /// 禅师对话（Gemini + corpus fallback）
  /// 返回 null 表示网络不可达（使用本地语料库降级）
  /// 返回包含 'exhausted': 'true' 表示对话轮次耗尽
  Future<Map<String, String>?> zenChat({
    required String message,
    required double pnl,
    String? mood,
    String? sessionId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl${ApiConstants.zenChat}'),
        headers: _headers,
        body: jsonEncode({
          'message': message,
          'pnl': pnl,
          if (mood != null) 'mood': mood,
          if (sessionId != null) 'sessionId': sessionId,
        }),
      );

      if (response.statusCode == 403) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return {
          'exhausted': 'true',
          'sessionId': data['sessionId'] as String? ?? '',
          'turnCount': '${data['turnCount'] ?? 10}',
          'maxTurns': '${data['maxTurns'] ?? 10}',
        };
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return {
          'original_cn': data['original_cn'] as String? ?? '',
          'source': data['source'] as String? ?? '',
          'poetic_en': data['poetic_en'] as String? ?? '',
          'sessionId': data['sessionId'] as String? ?? '',
          'turnCount': '${data['turnCount'] ?? 0}',
          'maxTurns': '${data['maxTurns'] ?? 10}',
          'mode': data['mode'] as String? ?? 'corpus',
        };
      }
    } catch (_) {}
    return null;
  }

  /// 获取每日金句
  Future<String?> getDailyQuote(double pnlPercentage) async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl${ApiConstants.zenQuote}?pnl=$pnlPercentage'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['quote'] as String?;
      }
    } catch (_) {}
    return null;
  }

  /// 获取随机临摹汉字 + 英文注脚
  Future<Map<String, String>?> getCalligraphyChar() async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl${ApiConstants.calligraphy}'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final character = data['character'] as String?;
        final english = data['english'] as String?;
        if (character != null && english != null) {
          return {'character': character, 'english': english};
        }
      }
    } catch (_) {}
    return null;
  }

  /// 获取静心数据（文段 + 曲线 + 音乐参数）
  Future<Map<String, dynamic>?> getCalmingData(double pnl, String mood) async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl${ApiConstants.calming}?pnl=$pnl&mood=${Uri.encodeComponent(mood)}'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  /// DAU 启动打点（fire-and-forget，吞掉所有异常）
  Future<void> reportLaunch({required Map<String, dynamic> deviceInfo}) async {
    try {
      await _client.post(
        Uri.parse('$_baseUrl${ApiConstants.launch}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(deviceInfo),
      );
    } catch (_) {}
  }

  void dispose() {
    _client.close();
  }
}
