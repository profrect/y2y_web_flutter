import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _cartItems = [];

  // 获取购物车列表
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);

  // 获取购物车商品总数
  int get totalItemsCount {
    return _cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  // 获取购物车总金额
  double get totalAmount {
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  // 添加商品到购物车
  void addToCart(Product product, {int quantity = 1, String? color, String? size}) {
    // 检查是否已存在相同商品
    final existingItemIndex = _cartItems.indexWhere((item) => 
        item.product.id == product.id && 
        item.selectedColor == color && 
        item.selectedSize == size);

    if (existingItemIndex >= 0) {
      // 商品已存在，增加数量
      final existingItem = _cartItems[existingItemIndex];
      if (existingItem.quantity + quantity <= product.stock) {
        existingItem.quantity += quantity;
      } else {
        // 超过库存，设置为最大库存
        existingItem.quantity = product.stock;
      }
    } else {
      // 添加新商品
      _cartItems.add(CartItem(
        product: product,
        quantity: quantity,
        selectedColor: color,
        selectedSize: size,
      ));
    }

    notifyListeners();
  }

  // 从购物车移除商品
  void removeFromCart(CartItem item) {
    _cartItems.remove(item);
    notifyListeners();
  }

  // 清空购物车
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // 更新商品数量
  void updateQuantity(CartItem item, int newQuantity) {
    if (newQuantity > 0 && newQuantity <= item.product.stock) {
      final index = _cartItems.indexOf(item);
      if (index >= 0) {
        _cartItems[index].quantity = newQuantity;
        notifyListeners();
      }
    }
  }

  // 检查商品是否在购物车中
  bool isInCart(int productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }
}
