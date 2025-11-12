import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// 通用API响应模型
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

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
    int statusCode,
  ) {
    return ApiResponse<T>(
      success: json['code'] == 1,
      data: json.containsKey('data') ? fromJsonT(json['data']) : null,
      message: json['message'] ?? json['error'] ?? 'Unknown error',
      statusCode: statusCode,
    );
  }
}

// 通用API服务类
class ApiClient {
  static const String baseUrl = 'https://api.y2y.com';
  final http.Client _client = http.Client();

  // 获取带认证的请求头
  Future<Map<String, String>> _getHeaders({bool requiresAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    };

    if (requiresAuth) {
      final token = await _getAuthToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // 获取认证令牌
  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // 通用GET请求
  Future<ApiResponse<T>> get<T>(
    String endpoint,
    T Function(Map<String, dynamic>) fromJsonT,
    {bool requiresAuth = false}
  ) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(requiresAuth: requiresAuth);

    try {
      final response = await _client.get(url, headers: headers);
      final jsonData = jsonDecode(response.body);
      
      final apiResponse = ApiResponse<T>.fromJson(
        jsonData,
        fromJsonT,
        response.statusCode,
      );

      if (!apiResponse.success) {
        throw Exception(apiResponse.message ?? 'API request failed');
      }

      return apiResponse;
    } catch (e) {
      rethrow;
    }
  }

  // 通用POST请求
  Future<ApiResponse<T>> post<T>(
    String endpoint,
    dynamic data,
    T Function(Map<String, dynamic>) fromJsonT,
    {bool requiresAuth = false}
  ) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(requiresAuth: requiresAuth);

    try {
      final response = await _client.post(
        url,
        headers: headers,
        body: jsonEncode(data),
      );
      
      // 处理空响应
      if (response.body.isEmpty) {
        return ApiResponse<T>(
          success: response.statusCode == 200,
          data: null,
          message: response.statusCode == 200 ? 'Success' : 'Failed',
          statusCode: response.statusCode,
        );
      }

      final jsonData = jsonDecode(response.body);
      final apiResponse = ApiResponse<T>.fromJson(
        jsonData,
        fromJsonT,
        response.statusCode,
      );

      if (!apiResponse.success) {
        throw Exception(apiResponse.message ?? 'API request failed');
      }

      return apiResponse;
    } catch (e) {
      rethrow;
    }
  }

  // 通用DELETE请求
  Future<ApiResponse<T>> delete<T>(
    String endpoint,
    T Function(Map<String, dynamic>) fromJsonT,
    {bool requiresAuth = true}
  ) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(requiresAuth: requiresAuth);

    try {
      final response = await _client.delete(url, headers: headers);
      final jsonData = jsonDecode(response.body);
      
      final apiResponse = ApiResponse<T>.fromJson(
        jsonData,
        fromJsonT,
        response.statusCode,
      );

      if (!apiResponse.success) {
        throw Exception(apiResponse.message ?? 'API request failed');
      }

      return apiResponse;
    } catch (e) {
      rethrow;
    }
  }

  // 关闭客户端
  void dispose() {
    _client.close();
  }
}