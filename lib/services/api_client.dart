import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// 通用 API 客户端（支持自动解析 T 或 List<T>）
class ApiClient {
  static const String baseUrl = 'https://api.y2y.com';
  final http.Client _client = http.Client();

  /// 获取请求头
  Future<Map<String, String>> _getHeaders({bool requiresAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    };

    if (requiresAuth) {
      final token = await _getAuthToken();
      if (token == null) throw Exception('未登录或 token 失效');
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// 获取认证 token
  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// 核心请求方法
  Future<R?> _sendRequest<R, T>(
    String method,
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? query,
    bool requiresAuth = false,
    T Function(Map<String, dynamic>)? fromJsonT,
  }) async {
    final uri = Uri.parse(
      '$baseUrl$endpoint',
    ).replace(queryParameters: query?.map((k, v) => MapEntry(k, v.toString())));

    final headers = await _getHeaders(requiresAuth: requiresAuth);
    http.Response response;

    try {
      switch (method.toUpperCase()) {
        case 'POST':
          response = await _client.post(
            uri,
            headers: headers,
            body: jsonEncode(data),
          );
          break;
        case 'PUT':
          response = await _client.put(
            uri,
            headers: headers,
            body: jsonEncode(data),
          );
          break;
        case 'DELETE':
          response = await _client.delete(uri, headers: headers);
          break;
        default:
          response = await _client.get(uri, headers: headers);
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        try {
          final err = jsonDecode(response.body);
          throw Exception(
            'API请求失败: ${response.statusCode}, ${err['message'] ?? response.body}',
          );
        } catch (_) {
          throw Exception('API请求失败: ${response.statusCode}, ${response.body}');
        }
      }

      if (response.body.isEmpty) return null;

      final decoded = jsonDecode(response.body);
      final dataField = decoded is Map && decoded.containsKey('data')
          ? decoded['data']
          : decoded;

      // 自动解析 R 类型
      if (fromJsonT != null && dataField != null) {
        if (R.toString().startsWith('List<')) {
          if (dataField is List) {
            return dataField
                    .map((e) => fromJsonT(e as Map<String, dynamic>))
                    .toList()
                as R;
          } else {
            return <T>[] as R;
          }
        } else {
          if (dataField is Map<String, dynamic>) {
            return fromJsonT(dataField) as R;
          } else {
            return null;
          }
        }
      }

      return dataField as R?;
    } catch (e) {
      throw Exception('请求错误: ${e.toString()}');
    }
  }

  /// GET
  Future<R?> get<R, T>(
    String endpoint, {
    Map<String, dynamic>? query,
    bool requiresAuth = false,
    T Function(Map<String, dynamic>)? fromJsonT,
  }) => _sendRequest<R, T>(
    'GET',
    endpoint,
    query: query,
    requiresAuth: requiresAuth,
    fromJsonT: fromJsonT,
  );

  /// POST
  Future<R?> post<R, T>(
    String endpoint,
    dynamic data, {
    bool requiresAuth = false,
    T Function(Map<String, dynamic>)? fromJsonT,
  }) => _sendRequest<R, T>(
    'POST',
    endpoint,
    data: data,
    requiresAuth: requiresAuth,
    fromJsonT: fromJsonT,
  );

  /// DELETE
  Future<R?> delete<R, T>(
    String endpoint, {
    bool requiresAuth = true,
    T Function(Map<String, dynamic>)? fromJsonT,
  }) => _sendRequest<R, T>(
    'DELETE',
    endpoint,
    requiresAuth: requiresAuth,
    fromJsonT: fromJsonT,
  );

  /// 关闭客户端
  void dispose() => _client.close();
}
