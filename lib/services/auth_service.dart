import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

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
class ApiService {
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

class AuthService {
  static const String _userKey = 'user_data';
  static const String _tokenKey = 'auth_token';
  final ApiService _apiService = ApiService();

  // 登录
  Future<User> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        '/api/user/login',
        {'username': username, 'password': password},
        (json) => json,
      );

      final user = User.fromJson(response.data!['userinfo']);
      await _saveUserData(user);
      await _saveToken(user.token);
      return user;
    } catch (e) {
      throw Exception('登录失败: ${e.toString()}');
    }
  }

  // 注册
  Future<User> register({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        '/api/user/register',
        {'username': username, 'password': password},
        (json) => json,
      );

      final user = User.fromJson(response.data!['userinfo']);
      await _saveUserData(user);
      await _saveToken(user.token);
      return user;
    } catch (e) {
      throw Exception('注册失败: ${e.toString()}');
    }
  }

  // 退出登录
  Future<void> logout() async {
    try {
      // 先尝试调用API退出登录（如果需要）
      try {
        await _apiService.post(
          '/api/user/logout',
          {},
          (json) => json,
          requiresAuth: true,
        );
      } catch (e) {
        // API调用失败时仍然继续清除本地数据
        debugPrint('退出登录API调用失败，但继续清除本地数据: $e');
      }
      
      // 清除本地存储的用户数据和令牌
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      await prefs.remove(_tokenKey);
    } catch (e) {
      throw Exception('退出登录失败: ${e.toString()}');
    }
  }

  // 检查用户是否已登录
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final hasToken = prefs.containsKey(_tokenKey);
    
    // 如果有令牌，验证其有效性
    if (hasToken) {
      return await validateToken();
    }
    
    return false;
  }

  // 获取当前登录用户信息
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);

      if (userJson != null) {
        final user = User.fromJson(jsonDecode(userJson));
        
        // 验证令牌是否仍然有效
        if (await validateToken()) {
          return user;
        } else {
          // 令牌无效，清除本地数据
          await logout();
          return null;
        }
      }
      
      return null;
    } catch (e) {
      debugPrint('获取用户信息失败: $e');
      return null;
    }
  }

  // 从服务器刷新用户信息
  Future<User?> refreshUserInfo() async {
    try {
      final response = await _apiService.get(
        '/api/user/info',
        (json) => json,
        requiresAuth: true,
      );

      final user = User.fromJson(response.data!['userinfo']);
      await _saveUserData(user);
      return user;
    } catch (e) {
      throw Exception('刷新用户信息失败: ${e.toString()}');
    }
  }

  // 获取认证令牌
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // 保存用户数据到本地
  Future<void> _saveUserData(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    } catch (e) {
      throw Exception('保存用户数据失败: ${e.toString()}');
    }
  }

  // 保存令牌到本地
  Future<void> _saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    } catch (e) {
      throw Exception('保存令牌失败: ${e.toString()}');
    }
  }

  // 验证令牌是否有效
  Future<bool> validateToken() async {
    try {
      final token = await getToken();
      
      // 检查令牌是否存在且非空
      if (token == null || token.isEmpty) {
        return false;
      }
      
      // 调用API验证令牌有效性
      try {
        final response = await _apiService.post(
          '/api/user/validate_token',
          {'token': token},
          (json) => json,
          requiresAuth: true,
        );
        return response.success;
      } catch (e) {
        // API调用失败，进行简单的本地验证
        // 实际项目中可能需要更复杂的令牌解析和验证逻辑
        return token.length > 10; // 简单的令牌长度检查
      }
    } catch (e) {
      debugPrint('验证令牌失败: $e');
      return false;
    }
  }

  // 发送验证码（例如用于忘记密码）
  Future<bool> sendVerificationCode({required String email}) async {
    try {
      final response = await _apiService.post(
        '/api/user/send_verification_code',
        {'email': email},
        (json) => json,
      );
      return response.success;
    } catch (e) {
      throw Exception('发送验证码失败: ${e.toString()}');
    }
  }

  // 重置密码
  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      final response = await _apiService.post(
        '/api/user/reset_password',
        {
          'email': email,
          'code': code,
          'new_password': newPassword,
        },
        (json) => json,
      );
      return response.success;
    } catch (e) {
      throw Exception('重置密码失败: ${e.toString()}');
    }
  }
}
