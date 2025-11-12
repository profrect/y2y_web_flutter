import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  static const String _userKey = 'user_data';
  static const String _tokenKey = 'auth_token';
  final ApiClient _apiClient = ApiClient();

  // 登录
  Future<User> login({
    required String username,
    required String password,
  }) async {
    try {
      // 调用统一请求类
      final response = await _apiClient
          .post<Map<String, dynamic>, Map<String, dynamic>>(
            '/api/user/login',
            {'username': username, 'password': password},
            fromJsonT: (data) => data, // 保留 Map
          );
      // 增强空值检查
      if (response == null || response['userinfo'] == null) {
        throw Exception('登录失败: 无效的响应数据');
      }
      final user = User.fromJson(response['userinfo']);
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
      final response = await _apiClient
          .post<Map<String, dynamic>, Map<String, dynamic>>(
            '/api/user/register',
            {'username': username, 'password': password},
            fromJsonT: (data) => data,
          );

      // 增强空值检查
      if (response == null || response['userinfo'] == null) {
        throw Exception('注册失败: 无效的响应数据');
      }

      final user = User.fromJson(response['userinfo']);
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
        await _apiClient.post('/api/user/logout', {}, requiresAuth: true);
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
      final response = await _apiClient
          .get<Map<String, dynamic>, Map<String, dynamic>>(
            '/api/user/info',
            requiresAuth: true,
            fromJsonT: (data) => data,
          );

      // 增强空值检查
      if (response == null || response['userinfo'] == null) {
        throw Exception('刷新用户信息失败: 无效的响应数据');
      }

      final user = User.fromJson(response['userinfo']);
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

      // 调用API验证令牌有效性，更新为新的ApiClient返回格式
      try {
        final response = await _apiClient
            .post<Map<String, dynamic>, Map<String, dynamic>>(
              '/api/user/validate_token',
              {'token': token},
              requiresAuth: true,
            );

        // 检查响应是否包含success字段或其他表示成功的标志
        return response != null &&
            (response.containsKey('success')
                ? response['success']
                : response.containsKey('code')
                ? response['code'] == 1
                : false);
      } catch (e) {
        // API调用失败，进行简单的本地验证
        // 实际项目中可能需要更复杂的令牌解析和验证逻辑
        debugPrint('令牌验证API调用失败: $e');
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
      final response = await _apiClient
          .post<Map<String, dynamic>, Map<String, dynamic>>(
            '/api/user/send_verification_code',
            {'email': email},
          );

      // 改进成功条件判断，支持多种响应格式
      return response != null &&
          ((response.containsKey('success') && response['success'] == true) ||
              (response.containsKey('code') && response['code'] == 1));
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
      final response = await _apiClient
          .post<Map<String, dynamic>, Map<String, dynamic>>(
            '/api/user/reset_password',
            {'email': email, 'code': code, 'new_password': newPassword},
          );

      // 改进成功条件判断，支持多种响应格式
      return response != null &&
          ((response.containsKey('success') && response['success'] == true) ||
              (response.containsKey('code') && response['code'] == 1));
    } catch (e) {
      throw Exception('重置密码失败: ${e.toString()}');
    }
  }
}
