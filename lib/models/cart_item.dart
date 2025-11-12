import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  final String? selectedColor;
  final String? selectedSize;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedColor,
    this.selectedSize,
  });

  // 计算商品总价
  double get totalPrice {
    return product.price * quantity;
  }

  // 增加数量
  void increaseQuantity() {
    if (quantity < product.stock) {
      quantity++;
    }
  }

  // 减少数量
  void decreaseQuantity() {
    if (quantity > 1) {
      quantity--;
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem &&
        other.product.id == product.id &&
        other.selectedColor == selectedColor &&
        other.selectedSize == selectedSize;
  }

  @override
  int get hashCode {
    return Object.hash(product.id, selectedColor, selectedSize);
  }

  // 从JSON创建CartItem实例
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
      selectedColor: json['selectedColor'],
      selectedSize: json['selectedSize'],
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'selectedColor': selectedColor,
      'selectedSize': selectedSize,
    };
  }
}
