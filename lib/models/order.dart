import 'package:intl/intl.dart';
import './cart_item.dart';

class Order {
  final String id;
  final List<CartItem> items;
  final double totalAmount;
  final DateTime dateTime;
  final String status;
  final String address;
  final String phone;
  final String paymentMethod;

  Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.dateTime,
    this.status = '待付款',
    required this.address,
    required this.phone,
    this.paymentMethod = '在线支付',
  });

  // 获取格式化的日期时间
  String get formattedDateTime {
    return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
  }

  // 获取格式化的总金额
  String get formattedTotalAmount {
    return '￥${totalAmount.toStringAsFixed(2)}';
  }

  // 获取订单项数量
  int get itemCount {
    return items.length;
  }

  // 从JSON创建订单实例
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      totalAmount: json['totalAmount'].toDouble(),
      dateTime: DateTime.parse(json['dateTime']),
      status: json['status'] ?? '待付款',
      address: json['address'],
      phone: json['phone'],
      paymentMethod: json['paymentMethod'] ?? '在线支付',
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'dateTime': dateTime.toIso8601String(),
      'status': status,
      'address': address,
      'phone': phone,
      'paymentMethod': paymentMethod,
    };
  }
}
