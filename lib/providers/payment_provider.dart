import 'package:flutter/foundation.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService _paymentService = PaymentService();
  List<Map<String, dynamic>> _paymentMethods = [];
  Map<String, dynamic>? _selectedPaymentMethod;
  bool _isLoading = false;
  Map<String, dynamic>? _lastPaymentResult;
  List<Map<String, dynamic>> _paymentHistory = [];

  List<Map<String, dynamic>> get paymentMethods => _paymentMethods;
  Map<String, dynamic>? get selectedPaymentMethod => _selectedPaymentMethod;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get lastPaymentResult => _lastPaymentResult;
  List<Map<String, dynamic>> get paymentHistory => _paymentHistory;

  // 初始化支付方式
  Future<void> initializePaymentMethods() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      _paymentMethods = await _paymentService.getPaymentMethods();
      if (_paymentMethods.isNotEmpty) {
        _selectedPaymentMethod = _paymentMethods[0];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to initialize payment methods: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 选择支付方式
  void selectPaymentMethod(Map<String, dynamic> method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  // 处理支付
  Future<Map<String, dynamic>> processPayment({
    required String orderId,
    required double amount,
  }) async {
    if (_selectedPaymentMethod == null) {
      throw Exception('No payment method selected');
    }

    try {
      _isLoading = true;
      notifyListeners();

      final result = await _paymentService.processPayment(
        orderId: orderId,
        amount: amount,
        paymentMethodId: _selectedPaymentMethod!['id'],
        paymentMethodName: _selectedPaymentMethod!['name'],
      );

      _lastPaymentResult = result;
      
      // 如果支付成功，加载最新的支付历史
      if (result['status'] == 'success') {
        await loadPaymentHistory();
      }

      return result;
    } catch (e) {
      if (kDebugMode) {
        print('Payment processing failed: $e');
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 加载支付历史
  Future<void> loadPaymentHistory() async {
    try {
      _isLoading = true;
      notifyListeners();

      _paymentHistory = await _paymentService.getPaymentHistory();
      // 按时间倒序排列
      _paymentHistory.sort((a, b) {
        final dateA = DateTime.parse(a['paymentTime']);
        final dateB = DateTime.parse(b['paymentTime']);
        return dateB.compareTo(dateA);
      });
    } catch (e) {
      if (kDebugMode) {
        print('Failed to load payment history: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 获取订单的支付状态
  Future<Map<String, dynamic>?> getOrderPaymentStatus(String orderId) async {
    try {
      return await _paymentService.getOrderPaymentStatus(orderId);
    } catch (e) {
      if (kDebugMode) {
        print('Failed to get order payment status: $e');
      }
      return null;
    }
  }

  // 处理退款
  Future<Map<String, dynamic>> processRefund({
    required String orderId,
    required double amount,
    required String reason,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final result = await _paymentService.processRefund(
        orderId: orderId,
        amount: amount,
        reason: reason,
      );

      return result;
    } catch (e) {
      if (kDebugMode) {
        print('Refund processing failed: $e');
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 验证支付密码
  Future<bool> verifyPaymentPassword(String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final isValid = await _paymentService.verifyPaymentPassword(password);
      return isValid;
    } catch (e) {
      if (kDebugMode) {
        print('Payment password verification failed: $e');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 清除上次支付结果
  void clearLastPaymentResult() {
    _lastPaymentResult = null;
    notifyListeners();
  }

  // 重置支付提供者状态
  void reset() {
    _selectedPaymentMethod = _paymentMethods.isNotEmpty ? _paymentMethods[0] : null;
    _lastPaymentResult = null;
    notifyListeners();
  }
}
