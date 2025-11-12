import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// 通用 API 响应模型
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int statusCode;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    required this.statusCode,
  });

  /// 支持 Map / List / 模型反序列化
  factory ApiResponse.fromJson(Map<String, dynamic> json, int statusCode) {
    return ApiResponse<T>(
      success: json['code'] == 1,
      data: json['data'],
      message: json['message'],
      statusCode: statusCode,
    );
  }
}

/// 通用 API 客户端
class ApiClient {
  static const String baseUrl = 'https://api.y2y.com';
  final http.Client _client = http.Client();

  /// 获取带认证的请求头
  Future<Map<String, String>> _getHeaders({bool requiresAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    };

    if (requiresAuth) {
      final token = await _getAuthToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// 获取认证令牌
  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// 核心请求方法
  Future<ApiResponse<T>> _sendRequest<T>(
    String method,
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? query,
    bool requiresAuth = false,
    T Function(dynamic)? fromJsonT,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint').replace(queryParameters: query);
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
        case 'DELETE':
          response = await _client.delete(uri, headers: headers);
          break;
        case 'PUT':
          response = await _client.put(
            uri,
            headers: headers,
            body: jsonEncode(data),
          );
          break;
        default:
          response = await _client.get(uri, headers: headers);
      }

      if (response.body.isEmpty) {
        return ApiResponse<T>(
          success: response.statusCode == 200,
          data: null,
          message: response.statusCode == 200 ? 'Success' : 'Empty response',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      return ApiResponse<T>.fromJson(
        decoded,
        response.statusCode,
      );
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: e.toString(),
        data: null,
        statusCode: 500,
      );
    }
  }

  /// GET
  Future<ApiResponse<T>> get<T>(
    String endpoint, Function(dynamic json) param1, {
    Map<String, dynamic>? query,
    bool requiresAuth = false,
    T Function(dynamic)? fromJsonT,
  }) => _sendRequest<T>(
    'GET',
    endpoint,
    query: query,
    requiresAuth: requiresAuth,
    fromJsonT: fromJsonT,
  );

  /// POST
  Future<ApiResponse<T>> post<T>(
    String endpoint,
    dynamic data, {
    bool requiresAuth = false,
    T Function(dynamic)? fromJsonT,
  }) => _sendRequest<T>(
    'POST',
    endpoint,
    data: data,
    requiresAuth: requiresAuth,
    fromJsonT: fromJsonT,
  );

  /// DELETE
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    bool requiresAuth = true,
    T Function(dynamic)? fromJsonT,
  }) => _sendRequest<T>(
    'DELETE',
    endpoint,
    requiresAuth: requiresAuth,
    fromJsonT: fromJsonT,
  );

  /// 关闭客户端
  void dispose() => _client.close();
}
