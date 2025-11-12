import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class OrderService {
  static const String _ordersKey = 'orders';

  // 创建订单
  Future<Order> createOrder({
    required List<CartItem> items,
    required double totalAmount,
    required String address,
    required String phone,
    String paymentMethod = '在线支付',
  }) async {
    // 模拟网络请求延迟
    await Future.delayed(const Duration(milliseconds: 500));

    // 创建新订单
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      items: items,
      totalAmount: totalAmount,
      dateTime: DateTime.now(),
      status: '待付款',
      address: address,
      phone: phone,
      paymentMethod: paymentMethod,
    );

    // 保存到本地
    await _saveOrder(order);

    return order;
  }

  // 获取用户的所有订单
  Future<List<Order>> getUserOrders() async {
    // 模拟网络请求延迟
    await Future.delayed(const Duration(milliseconds: 300));

    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getString(_ordersKey);

    if (ordersJson != null) {
      final List<dynamic> ordersList = jsonDecode(ordersJson);
      return ordersList.map((order) => Order.fromJson(order)).toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)); // 按时间倒序排列
    }

    // 如果没有订单，返回一些模拟数据
    return _getMockOrders();
  }

  // 获取单个订单详情
  Future<Order?> getOrderById(String id) async {
    final orders = await getUserOrders();
    return orders.firstWhere((order) => order.id == id);
  }

  // 更新订单状态
  Future<void> updateOrderStatus(String orderId, String status) async {
    // 模拟网络请求延迟
    await Future.delayed(const Duration(milliseconds: 300));

    final orders = await getUserOrders();
    final orderIndex = orders.indexWhere((order) => order.id == orderId);

    if (orderIndex != -1) {
      orders[orderIndex] = Order(
        id: orders[orderIndex].id,
        items: orders[orderIndex].items,
        totalAmount: orders[orderIndex].totalAmount,
        dateTime: orders[orderIndex].dateTime,
        status: status,
        address: orders[orderIndex].address,
        phone: orders[orderIndex].phone,
        paymentMethod: orders[orderIndex].paymentMethod,
      );

      // 保存更新后的订单列表
      await _saveOrders(orders);
    }
  }

  // 取消订单
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, '已取消');
  }

  // 删除订单
  Future<void> deleteOrder(String orderId) async {
    // 模拟网络请求延迟
    await Future.delayed(const Duration(milliseconds: 300));

    final orders = await getUserOrders();
    final updatedOrders = orders.where((order) => order.id != orderId).toList();
    await _saveOrders(updatedOrders);
  }

  // 保存单个订单
  Future<void> _saveOrder(Order order) async {
    final orders = await getUserOrders();
    orders.insert(0, order);
    await _saveOrders(orders);
  }

  // 保存订单列表
  Future<void> _saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = jsonEncode(orders.map((order) => order.toJson()).toList());
    await prefs.setString(_ordersKey, ordersJson);
  }

  // 获取模拟订单数据
  List<Order> _getMockOrders() {
    return [
      Order(
        id: '1001',
        items: [
          CartItem(
            product: Product(
              id: 1,
              name: 'iPhone 15 Pro Max',
              description: '钛金属设计，A17 Pro芯片',
              price: 9999.0,
              originalPrice: 10999.0,
              imageUrl: 'https://picsum.photos/seed/iphone/400/400',
              imageUrls: ['https://picsum.photos/seed/iphone/400/400'],
              category: '手机',
              stock: 100,
              sales: 1234,
              rating: 4.8,
            ),
            quantity: 1,
          ),
        ],
        totalAmount: 9999.0,
        dateTime: DateTime.now().subtract(const Duration(days: 1)),
        status: '待发货',
        address: '北京市朝阳区某某街道123号',
        phone: '13800138000',
        paymentMethod: '在线支付',
      ),
      Order(
        id: '1002',
        items: [
          CartItem(
            product: Product(
              id: 2,
              name: 'MacBook Pro 16英寸',
              description: 'M3 Pro芯片，超强性能',
              price: 19999.0,
              originalPrice: 21999.0,
              imageUrl: 'https://picsum.photos/seed/macbook/400/400',
              imageUrls: ['https://picsum.photos/seed/macbook/400/400'],
              category: '电脑',
              stock: 50,
              sales: 892,
              rating: 4.9,
            ),
            quantity: 1,
          ),
          CartItem(
            product: Product(
              id: 3,
              name: 'Apple Watch Series 9',
              description: '健康监测，运动追踪',
              price: 2999.0,
              originalPrice: 3199.0,
              imageUrl: 'https://picsum.photos/seed/watch/400/400',
              imageUrls: ['https://picsum.photos/seed/watch/400/400'],
              category: '手表',
              stock: 200,
              sales: 2345,
              rating: 4.7,
            ),
            quantity: 1,
          ),
        ],
        totalAmount: 22998.0,
        dateTime: DateTime.now().subtract(const Duration(days: 3)),
        status: '已完成',
        address: '上海市浦东新区某某路456号',
        phone: '13900139000',
        paymentMethod: '在线支付',
      ),
    ];
  }
}


