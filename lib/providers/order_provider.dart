import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  final OrderService _orderService = OrderService();

  // 获取订单列表
  List<Order> get orders => _orders;

  // 获取加载状态
  bool get isLoading => _isLoading;

  // 获取错误信息
  String? get error => _error;

  // 加载订单列表
  Future<void> loadOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getUserOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 创建新订单
  Future<Order?> createOrder({
    required List<CartItem> items,
    required double totalAmount,
    required String address,
    required String phone,
    String paymentMethod = '在线支付',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = await _orderService.createOrder(
        items: items,
        totalAmount: totalAmount,
        address: address,
        phone: phone,
        paymentMethod: paymentMethod,
      );

      // 添加到订单列表
      _orders.insert(0, order);
      notifyListeners();
      return order;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 获取单个订单
  Order? getOrderById(String id) {
    return _orders.firstWhere((order) => order.id == id, orElse: () => Order(
      id: '',
      items: [],
      totalAmount: 0,
      dateTime: DateTime.now(),
      address: '',
      phone: '',
    ));
  }

  // 更新订单状态
  Future<void> updateOrderStatus(String orderId, String status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.updateOrderStatus(orderId, status);
      // 更新本地订单状态
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex != -1) {
        _orders[orderIndex] = Order(
          id: _orders[orderIndex].id,
          items: _orders[orderIndex].items,
          totalAmount: _orders[orderIndex].totalAmount,
          dateTime: _orders[orderIndex].dateTime,
          status: status,
          address: _orders[orderIndex].address,
          phone: _orders[orderIndex].phone,
          paymentMethod: _orders[orderIndex].paymentMethod,
        );
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 取消订单
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, '已取消');
  }

  // 删除订单
  Future<void> deleteOrder(String orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.deleteOrder(orderId);
      // 从本地列表移除
      _orders.removeWhere((order) => order.id == orderId);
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

  // 获取指定状态的订单
  List<Order> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  // 获取所有订单状态
  List<String> getOrderStatuses() {
    return const ['待付款', '待发货', '待收货', '已完成', '已取消'];
  }
}
