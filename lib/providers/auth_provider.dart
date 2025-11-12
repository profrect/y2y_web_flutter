import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  final AuthService _authService = AuthService();

  // 获取当前用户
  User? get user => _user;

  // 获取加载状态
  bool get isLoading => _isLoading;

  // 获取错误信息
  String? get error => _error;

  // 获取登录状态
  bool get isLoggedIn => _user != null && _user!.isLoggedIn;

  // 初始化，检查用户是否已登录
  Future<void> init() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final currentUser = await _authService.getCurrentUser();
      _user = currentUser;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 登录
  Future<void> login({required String username, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authService.login(username: username, password: password);
      _user = user;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 注册
  Future<void> register({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authService.register(
        username: username,
        password: password,
      );
      _user = user;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 退出登录
  Future<void> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.logout();
      _user = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 清除错误信息
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // 更新用户信息
  void updateUser(User user) {
    _user = user;
    notifyListeners();
  }
}
