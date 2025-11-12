import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/performance_service.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ApiService _apiService = ApiService();
  final PerformanceService _performanceService = PerformanceService();
  
  Product? product;
  bool isLoading = true;
  String? errorMessage;
  int currentImageIndex = 0;
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _loadProductDetails();
  }
  
  @override
  void dispose() {
    _performanceService.endPageAnalytics('ProductDetailScreen');
    super.dispose();
  }

  Future<void> _initializeServices() async {
    await _performanceService.initialize();
  }

  // 加载商品详情
  Future<void> _loadProductDetails() async {
    final startTime = DateTime.now().millisecondsSinceEpoch;
    final productId = widget.productId.toString();
    
    // 使用请求去重，避免重复加载
    if (!_performanceService.shouldRequest('product_$productId')) {
      return;
    }
    
    try {
      _performanceService.startPageAnalytics('ProductDetailScreen');
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final productData = await _apiService.getProductDetails(widget.productId);
      setState(() {
        product = productData;
        isLoading = false;
      });
      
      // 记录性能
      _performanceService.recordPerformance('加载商品详情', startTime, tag: '网络请求');
      
      // 预加载所有商品图片
      if (product != null && product!.imageUrls.isNotEmpty) {
        // ignore: use_build_context_synchronously
        await _performanceService.preloadImages(context, product!.imageUrls);
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = '加载商品详情失败';
      });
    } finally {
      _performanceService.completeRequest('product_$productId');
    }
  }

  // 增加数量
  void _increaseQuantity() {
    if (product != null && quantity < product!.stock) {
      _performanceService.debounce(
        'increase_quantity',
        const Duration(milliseconds: 100),
        () {
          setState(() {
            quantity++;
          });
        },
      );
    } else {
      Fluttertoast.showToast(msg: '已达到最大库存');
    }
  }

  // 减少数量
  void _decreaseQuantity() {
    if (quantity > 1) {
      _performanceService.debounce(
        'decrease_quantity',
        const Duration(milliseconds: 100),
        () {
          setState(() {
            quantity--;
          });
        },
      );
    }
  }

  // 添加到购物车
  void _addToCart() {
    if (product != null) {
      _performanceService.debounce(
        'add_to_cart_${product!.id}',
        const Duration(milliseconds: 500),
        () {
          final cartProvider = Provider.of<CartProvider>(context, listen: false);
          cartProvider.addToCart(product!, quantity: quantity);
          Fluttertoast.showToast(msg: '已添加到购物车');
        },
      );
    }
  }

  // 立即购买
  void _buyNow() {
    // 这里将跳转到确认订单页面
    Fluttertoast.showToast(msg: '跳转到订单确认页面');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('商品详情'),
        backgroundColor: Colors.blue,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blue))
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(errorMessage!),
                      TextButton(
                        onPressed: _loadProductDetails,
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                )
              : product != null
                  ? _buildContent()
                  : const SizedBox(),
      bottomNavigationBar: product != null ? _buildBottomBar() : null,
    );
  }

  // 构建主内容
  Widget _buildContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 图片轮播
          _buildImageCarousel(),
          
          const SizedBox(height: 16),
          
          // 商品基本信息
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 价格信息
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '¥${product!.price}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (product!.originalPrice > product!.price) ...[
                      Text(
                        '¥${product!.originalPrice}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // 商品名称
                Text(
                  product!.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // 销售信息
                Row(
                  children: [
                    Text(
                      '已售${product!.sales} | 库存${product!.stock}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.yellow, size: 16),
                        Text(
                          '${product!.rating}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 分割线
          Container(
            height: 8,
            color: Colors.grey[100],
          ),
          
          // 商品描述
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '商品详情',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  product!.description,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // 构建图片轮播
  Widget _buildImageCarousel() {
    return Stack(
      children: [
        CarouselSlider.builder(
          itemCount: product!.imageUrls.length,
          options: CarouselOptions(
            height: 350,
            viewportFraction: 1.0,
            enableInfiniteScroll: false,
            onPageChanged: (index, reason) {
              setState(() {
                currentImageIndex = index;
              });
            },
          ),
          itemBuilder: (context, index, realIndex) {
            return _performanceService.getCachedImageWidget(
              product!.imageUrls[index],
              'https://picsum.photos/400',
              fit: BoxFit.contain,
              width: double.infinity,
            );
          },
        ),
        
        // 图片指示器
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: product!.imageUrls.asMap().entries.map((entry) {
                return Container(
                  width: 8.0,
                  height: 8.0,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentImageIndex == entry.key
                        ? Colors.white
                        // ignore: deprecated_member_use
                        : Colors.white.withOpacity(0.5),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // 构建底部操作栏
  Widget _buildBottomBar() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          // 数量选择器
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _decreaseQuantity,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Center(child: Text('-')),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('$quantity'),
                ),
                GestureDetector(
                  onTap: _increaseQuantity,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Center(child: Text('+')),
                  ),
                ),
              ],
            ),
          ),
          
          const Spacer(),
          
          // 加入购物车按钮
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _addToCart,
              child: Container(
                height: 44,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Center(
                  child: Text(
                    '加入购物车',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // 立即购买按钮
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _buyNow,
              child: Container(
                height: 44,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Center(
                  child: Text(
                    '立即购买',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
