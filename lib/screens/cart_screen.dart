import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';
import '../services/performance_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final PerformanceService _performanceService = PerformanceService();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await _performanceService.initialize();
    _performanceService.startPageAnalytics('CartScreen');
    _isInitialized = true;
  }

  @override
  void dispose() {
    if (_isInitialized) {
      _performanceService.endPageAnalytics('CartScreen');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('购物车'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _clearCart(context),
          ),
        ],
      ),
      body: _buildContent(context),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  // 构建主内容
  Widget _buildContent(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final cartItems = cartProvider.cartItems;

    if (cartItems.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('购物车是空的', style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: cartItems.length,
      itemBuilder: (context, index) {
        final item = cartItems[index];
        return _buildCartItem(context, item);
      },
    );
  }

  // 构建购物车项
  Widget _buildCartItem(BuildContext context, CartItem item) {
    Provider.of<CartProvider>(context, listen: false);
    return _performanceService.buildOptimizedListItem(
      context,
      item,
      (context, cartItem) => _buildCartItemContent(context, cartItem),
    );
  }

  Widget _buildCartItemContent(BuildContext context, CartItem item) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // 商品图片
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
              child: _performanceService.getCachedImageWidget(
                item.product.imageUrl,
                'https://picsum.photos/200',
                fit: BoxFit.cover,
                width: 80,
                height: 80,
              ),
            ),

            const SizedBox(width: 12),

            // 商品信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    '¥${item.product.price}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),

                  if (item.selectedColor != null || item.selectedSize != null)
                    Text(
                      '${item.selectedColor ?? ''} ${item.selectedSize ?? ''}'
                          .trim(),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                ],
              ),
            ),

            // 数量控制
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 数量选择器
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (item.quantity > 1) {
                          _performanceService.debounce(
                            'update_quantity_${item.product.id}',
                            const Duration(milliseconds: 150),
                            () => cartProvider.updateQuantity(
                              item,
                              item.quantity - 1,
                            ),
                          );
                        }
                      },
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Center(child: Text('-')),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('${item.quantity}'),
                    ),
                    GestureDetector(
                      onTap: () {
                        if (item.quantity < item.product.stock) {
                          _performanceService.debounce(
                            'update_quantity_${item.product.id}',
                            const Duration(milliseconds: 150),
                            () => cartProvider.updateQuantity(
                              item,
                              item.quantity + 1,
                            ),
                          );
                        } else {
                          Fluttertoast.showToast(msg: '已达到最大库存');
                        }
                      },
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Center(child: Text('+')),
                      ),
                    ),
                  ],
                ),

                // 删除按钮
                GestureDetector(
                  onTap: () {
                    _performanceService.debounce(
                      'remove_from_cart_${item.product.id}',
                      const Duration(milliseconds: 300),
                      () {
                        cartProvider.removeFromCart(item);
                        Fluttertoast.showToast(msg: '已从购物车移除');
                      },
                    );
                  },
                  child: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 构建底部结算栏
  Widget _buildBottomBar(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final cartItems = cartProvider.cartItems;

    if (cartItems.isEmpty) {
      return const SizedBox();
    }

    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          // 总价信息
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '合计',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    '¥${cartProvider.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),
            
          // 结算按钮
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: ElevatedButton(
              onPressed: () => _checkout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                fixedSize: const Size(120, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: Text(
                '结算(${cartProvider.totalItemsCount})',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 清空购物车
  void _clearCart(BuildContext context) {
    if (!_performanceService.throttle(
      'clear_cart',
      const Duration(milliseconds: 500),
    )) {
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认清空'),
        content: const Text('确定要清空购物车吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<CartProvider>(context, listen: false).clearCart();
              Fluttertoast.showToast(msg: '购物车已清空');
              Navigator.pop(context);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // 结算
  void _checkout(BuildContext context) {
    if (!_performanceService.throttle(
      'checkout',
      const Duration(milliseconds: 1000),
    )) {
      return;
    }

    final startTime = DateTime.now().millisecondsSinceEpoch;

    // 跳转到订单确认页面
    Fluttertoast.showToast(msg: '跳转到订单确认页面');

    if (_isInitialized) {
      _performanceService.recordPerformance('跳转结算页面', startTime, tag: '页面导航');
    }
  }
}
