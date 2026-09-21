import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config.dart';

/// 后端响应:status 为 HTTP 状态码,body 为已解析 JSON。
/// 不可达的请求(超时/连接失败)返回 null,由调用方决定回落策略。
class ApiResponse {
  const ApiResponse({required this.status, required this.body});

  final int status;
  final Map<String, dynamic> body;

  bool get ok => status >= 200 && status < 300;
  String? get errorDescription =>
      body['error_description'] as String? ?? body['error'] as String?;
}

/// 行程有谱后端客户端。零依赖,基于 dart:io HttpClient。
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final HttpClient _client = HttpClient()..connectionTimeout = kApiTimeout;

  Future<ApiResponse?> _send(
    String method,
    String path,
    Map<String, dynamic>? body, {
    String? bearer,
  }) async {
    try {
      final Uri uri = Uri.parse('$kApiBaseUrl$path');
      final HttpClientRequest request = await _client.openUrl(method, uri);
      request.headers.contentType = ContentType.json;
      if (bearer != null && bearer.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
      }
      if (body != null) {
        request.write(jsonEncode(body));
      }
      final HttpClientResponse response = await request.close().timeout(
        kApiTimeout * 2,
      );
      final String text = await response
          .transform(utf8.decoder)
          .join()
          .timeout(kApiTimeout * 2);
      Map<String, dynamic> decoded;
      try {
        decoded = jsonDecode(text) as Map<String, dynamic>;
      } catch (_) {
        decoded = <String, dynamic>{};
      }
      return ApiResponse(status: response.statusCode, body: decoded);
    } on SocketException {
      return null;
    } on HttpException {
      return null;
    } on TimeoutException {
      return null;
    } on HandshakeException {
      return null;
    }
  }

  Future<ApiResponse?> get(String path, {String? bearer}) =>
      _send('GET', path, null, bearer: bearer);

  Future<ApiResponse?> post(
    String path,
    Map<String, dynamic> body, {
    String? bearer,
  }) => _send('POST', path, body, bearer: bearer);

  Future<ApiResponse?> put(
    String path,
    Map<String, dynamic> body, {
    String? bearer,
  }) => _send('PUT', path, body, bearer: bearer);

  Future<ApiResponse?> delete(String path, {String? bearer}) =>
      _send('DELETE', path, null, bearer: bearer);

  /// 服务健康检查;返回 authMode(local/gateway),不可达返回 null。
  Future<String?> healthMode() async {
    final ApiResponse? res = await get('/api/health');
    if (res == null || !res.ok) return null;
    return res.body['authMode'] as String?;
  }
}
