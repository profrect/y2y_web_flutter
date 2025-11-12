import '../models/product.dart';

class ProductService {
  // 获取所有商品
  Future<List<Product>> getProducts() async {
    // 模拟网络延迟
    await Future.delayed(const Duration(milliseconds: 300));
    
    // 返回模拟商品数据
    return [
      Product(
        id: 1,
        name: '智能手机 Pro Max',
        description: '高性能智能手机，配备最新处理器和专业相机系统',
        price: 9999.00,
        originalPrice: 10999.00,
        imageUrl: 'https://via.placeholder.com/300',
        imageUrls: ['https://via.placeholder.com/300'],
        category: '电子产品',
        stock: 100,
        rating: 4.8,
        sales: 10000
      ),
      Product(
        id: 2,
        name: '无线蓝牙耳机',
        description: '主动降噪，长续航，舒适佩戴',
        price: 1299.00,
        originalPrice: 1499.00,
        imageUrl: 'https://via.placeholder.com/300',
        imageUrls: ['https://via.placeholder.com/300'],
        category: '电子产品',
        stock: 200,
        rating: 4.5,
        sales: 5000
      ),
      Product(
        id: 3,
        name: '时尚休闲外套',
        description: '轻薄透气，舒适时尚的春秋外套',
        price: 599.00,
        originalPrice: 799.00,
        imageUrl: 'https://via.placeholder.com/300',
        imageUrls: ['https://via.placeholder.com/300'],
        category: '服装',
        stock: 150,
        rating: 4.3,
        sales: 3000
      ),
      Product(
        id: 4,
        name: '智能手表',
        description: '健康监测，运动追踪，多功能智能手表',
        price: 2999.00,
        originalPrice: 3499.00,
        imageUrl: 'https://via.placeholder.com/300',
        imageUrls: ['https://via.placeholder.com/300'],
        category: '电子产品',
        stock: 80,
        rating: 4.6,
        sales: 2000
      )
    ];
  }
  // 模拟获取搜索结果
  Future<List<Product>> searchProducts(String keyword) async {
    // 模拟网络延迟
    await Future.delayed(const Duration(milliseconds: 500));
    
    // 返回模拟数据
    return [
      Product(
        id: 1,
        name: '搜索结果商品1',
        description: '这是一个搜索结果商品的描述',
        price: 199.99,
        originalPrice: 299.99,
        imageUrl: 'https://via.placeholder.com/300',
        imageUrls: ['https://via.placeholder.com/300'],
        category: '电子产品',
        stock: 100,
        rating: 4.5,
        sales: 1000,
      ),
      Product(
        id: 2,
        name: '搜索结果商品2',
        description: '这是另一个搜索结果商品的描述',
        price: 99.99,
        originalPrice: 199.99,
        imageUrl: 'https://via.placeholder.com/300',
        imageUrls: ['https://via.placeholder.com/300'],
        category: '服装',
        stock: 50,
        rating: 4.2,
        sales: 500,
      ),
    ];
  }
  
  // 模拟获取推荐商品
  Future<List<Product>> getRecommendedProducts() async {
    // 模拟网络延迟
    await Future.delayed(const Duration(milliseconds: 300));
    
    // 返回模拟数据
    return [
      Product(
        id: 3,
        name: '推荐商品1',
        description: '这是一个推荐商品的描述',
        price: 299.99,
        originalPrice: 399.99,
        imageUrl: 'https://via.placeholder.com/300',
        imageUrls: ['https://via.placeholder.com/300'],
        category: '家居',
        stock: 200,
        rating: 4.8,
        sales: 2000,
      ),
    ];
  }
}