import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';

class PaymentService {
  static const String _paymentHistoryKey = 'payment_history';
  static const String _paymentMethodsKey = 'payment_methods';

  // 支付方式列表
  final List<Map<String, dynamic>> _defaultPaymentMethods = [
    {
      'id': 'alipay',
      'name': '支付宝',
      'icon': 'assets/icons/alipay.png',
      'description': '推荐使用支付宝支付',
    },
    {
      'id': 'wechat',
      'name': '微信支付',
      'icon': 'assets/icons/wechat.png',
      'description': '使用微信扫码支付',
    },
    {
      'id': 'creditcard',
      'name': '银行卡支付',
      'icon': 'assets/icons/creditcard.png',
      'description': '支持国内主要银行',
    },
  ];

  // 初始化支付方式
  Future<void> initializePaymentMethods() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_paymentMethodsKey)) {
      await prefs.setString(
        _paymentMethodsKey,
        jsonEncode(_defaultPaymentMethods),
      );
    }
  }

  // 获取所有支付方式
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    final prefs = await SharedPreferences.getInstance();
    final methodsJson = prefs.getString(_paymentMethodsKey);
    
    if (methodsJson == null) {
      await initializePaymentMethods();
      return _defaultPaymentMethods;
    }
    
    return List<Map<String, dynamic>>.from(jsonDecode(methodsJson));
  }

  // 模拟支付过程
  Future<Map<String, dynamic>> processPayment({
    required String orderId,
    required double amount,
    required String paymentMethodId,
    required String paymentMethodName,
  }) async {
    // 模拟网络延迟
    await Future.delayed(const Duration(seconds: 2));

    // 模拟支付成功（95%概率）
    final isSuccess = DateTime.now().millisecond % 20 != 0;

    final paymentResult = {
      'orderId': orderId,
      'amount': amount,
      'paymentMethodId': paymentMethodId,
      'paymentMethodName': paymentMethodName,
      'paymentTime': DateTime.now().toIso8601String(),
      'transactionId': 'TXN${DateTime.now().millisecondsSinceEpoch}',
      'status': isSuccess ? 'success' : 'failed',
      'message': isSuccess ? '支付成功' : '支付失败，请稍后重试',
    };

    // 保存支付历史
    if (isSuccess) {
      await _savePaymentHistory(paymentResult);
    }

    return paymentResult;
  }

  // 保存支付历史
  Future<void> _savePaymentHistory(Map<String, dynamic> paymentData) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_paymentHistoryKey);
    List<Map<String, dynamic>> history = [];

    if (historyJson != null) {
      history = List<Map<String, dynamic>>.from(jsonDecode(historyJson));
    }

    history.add(paymentData);
    await prefs.setString(_paymentHistoryKey, jsonEncode(history));
  }

  // 获取支付历史
  Future<List<Map<String, dynamic>>> getPaymentHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_paymentHistoryKey);

    if (historyJson == null) {
      return [];
    }

    return List<Map<String, dynamic>>.from(jsonDecode(historyJson));
  }

  // 获取订单的支付状态
  Future<Map<String, dynamic>?> getOrderPaymentStatus(String orderId) async {
    final history = await getPaymentHistory();
    return history.firstWhere(
      (item) => item['orderId'] == orderId,
      orElse: () => {},
    );
  }

  // 模拟退款
  Future<Map<String, dynamic>> processRefund({
    required String orderId,
    required double amount,
    required String reason,
  }) async {
    // 模拟网络延迟
    await Future.delayed(const Duration(seconds: 2));

    // 模拟退款成功（90%概率）
    final isSuccess = DateTime.now().millisecond % 10 != 0;

    return {
      'orderId': orderId,
      'amount': amount,
      'refundTime': DateTime.now().toIso8601String(),
      'refundId': 'REFUND${DateTime.now().millisecondsSinceEpoch}',
      'reason': reason,
      'status': isSuccess ? 'success' : 'failed',
      'message': isSuccess ? '退款申请已提交，预计1-7个工作日到账' : '退款失败，请稍后重试',
    };
  }

  // 生成支付二维码URL（模拟）
  String generatePaymentQrCodeUrl(String orderId, double amount) {
    // 实际应用中，这里应该调用支付平台的API生成真实的二维码
    // 这里只是模拟一个URL
    return 'https://picsum.photos/400/400?orderId=$orderId&amount=$amount';
  }

  // 验证支付密码（模拟）
  Future<bool> verifyPaymentPassword(String password) async {
    // 模拟网络延迟
    await Future.delayed(const Duration(milliseconds: 500));
    
    // 这里只是模拟，实际应用中应该调用安全的验证接口
    // 演示用：密码为123456时验证通过
    return password == '123456';
  }
}
