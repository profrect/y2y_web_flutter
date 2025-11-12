import 'dart:convert';
import '../models/product.dart';
import '../models/category.dart';
import '../models/banner.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // 模拟获取单个商品详情
  Future<Product> getProductDetails(int productId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    // 根据ID返回对应的商品数据
    if (productId == 1) {
      return Product(
        id: 1,
        name: 'iPhone 15 Pro Max',
        description:
            '全新A17 Pro芯片，钛金属设计，专业级相机系统。支持USB-C接口，动态岛功能，全天候显示。120Hz ProMotion自适应刷新率屏幕，提供流畅的视觉体验。高达29小时的视频播放时间，满足一整天的使用需求。',
        price: 9999,
        originalPrice: 10999,
        imageUrl: 'https://picsum.photos/seed/iphone1/400/400',
        imageUrls: [
          'https://picsum.photos/seed/iphone1/400/400',
          'https://picsum.photos/seed/iphone2/400/400',
          'https://picsum.photos/seed/iphone3/400/400',
          'https://picsum.photos/seed/iphone4/400/400',
        ],
        category: '手机数码',
        stock: 50,
        rating: 4.8,
        sales: 1250,
      );
    } else if (productId == 2) {
      return Product(
        id: 2,
        name: 'MacBook Pro 16英寸',
        description:
            'M3 Max芯片，超长续航，沉浸式体验。配备Liquid视网膜XDR显示屏，高达16核CPU和40核GPU。100GB/s统一内存带宽，支持高达128GB统一内存。多达8TB存储空间，满足专业工作需求。',
        price: 19999,
        originalPrice: 21999,
        imageUrl: 'https://picsum.photos/seed/mac1/400/400',
        imageUrls: [
          'https://picsum.photos/seed/mac1/400/400',
          'https://picsum.photos/seed/mac2/400/400',
          'https://picsum.photos/seed/mac3/400/400',
        ],
        category: '电脑办公',
        stock: 30,
        rating: 4.9,
        sales: 820,
      );
    } else {
      // 返回默认商品
      return Product(
        id: productId,
        name: '商品名称',
        description: '这是一个优质商品，品质保证，值得信赖。',
        price: 999,
        originalPrice: 1299,
        imageUrl: 'https://picsum.photos/seed/default/400/400',
        imageUrls: ['https://picsum.photos/seed/default/400/400'],
        category: '其他分类',
        stock: 100,
        rating: 4.5,
        sales: 500,
      );
    }
  }

  // 模拟获取推荐商品
  Future<List<Product>> getRecommendedProducts() async {
    // 模拟网络延迟
    await Future.delayed(const Duration(milliseconds: 300));

    // 返回模拟数据
    return [
      Product(
        id: 1,
        name: 'iPhone 15 Pro Max',
        description: '全新A17 Pro芯片，钛金属设计，专业级相机系统',
        price: 9999,
        originalPrice: 10999,
        imageUrl: 'https://picsum.photos/seed/iphone1/400/400',
        imageUrls: [
          'https://picsum.photos/seed/iphone1/400/400',
          'https://picsum.photos/seed/iphone2/400/400',
          'https://picsum.photos/seed/iphone3/400/400',
        ],
        category: '手机数码',
        stock: 50,
        rating: 4.8,
        sales: 1250,
      ),
      Product(
        id: 2,
        name: 'MacBook Pro 16英寸',
        description: 'M3 Max芯片，超长续航，沉浸式体验',
        price: 19999,
        originalPrice: 21999,
        imageUrl: 'https://picsum.photos/seed/mac1/400/400',
        imageUrls: [
          'https://picsum.photos/seed/mac1/400/400',
          'https://picsum.photos/seed/mac2/400/400',
        ],
        category: '电脑办公',
        stock: 30,
        rating: 4.9,
        sales: 820,
      ),
      Product(
        id: 3,
        name: 'AirPods Pro 2',
        description: '主动降噪，通透模式，自适应音频',
        price: 1899,
        originalPrice: 1999,
        imageUrl: 'https://picsum.photos/seed/airpods1/400/400',
        imageUrls: [
          'https://picsum.photos/seed/airpods1/400/400',
          'https://picsum.photos/seed/airpods2/400/400',
        ],
        category: '音频设备',
        stock: 100,
        rating: 4.7,
        sales: 2150,
      ),
      Product(
        id: 4,
        name: 'iPad Pro 12.9英寸',
        description: 'M2芯片，Liquid视网膜XDR显示屏',
        price: 8999,
        originalPrice: 9999,
        imageUrl: 'https://picsum.photos/seed/ipad1/400/400',
        imageUrls: [
          'https://picsum.photos/seed/ipad1/400/400',
          'https://picsum.photos/seed/ipad2/400/400',
        ],
        category: '平板电脑',
        stock: 45,
        rating: 4.8,
        sales: 950,
      ),
    ];
  }

  // 模拟获取热门商品
  Future<List<Product>> getHotProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      Product(
        id: 5,
        name: '智能手表 Series 9',
        description: '全天候视网膜显示屏，先进健康监测',
        price: 3999,
        originalPrice: 4299,
        imageUrl: 'https://picsum.photos/seed/watch1/400/400',
        imageUrls: ['https://picsum.photos/seed/watch1/400/400'],
        category: '智能穿戴',
        stock: 60,
        rating: 4.6,
        sales: 1580,
      ),
      Product(
        id: 6,
        name: '无线充电器 15W',
        description: '快速充电，多设备兼容',
        price: 199,
        originalPrice: 299,
        imageUrl: 'https://picsum.photos/seed/charger1/400/400',
        imageUrls: ['https://picsum.photos/seed/charger1/400/400'],
        category: '手机配件',
        stock: 200,
        rating: 4.5,
        sales: 3200,
      ),
    ];
  }

  // 模拟获取分类列表
  Future<List<Category>> getCategories() async {
    final response = http.get(
      Uri.parse('https://api.y2y.com/api/xilumarket.product_category/lists'),
    );
    return response.then((value) {
      final json = jsonDecode(value.body);
      final List<Category> categories = [];
      for (final item in json['data']) {
        categories.add(
          Category(
            id: item['id'],
            name: item['name'],
            fees: item['fees'],
            thumb_image_text: item['thumb_image_text'],
          ),
        );
      }
      return categories;
    });
  }

  // 模拟获取轮播图数据
  Future<List<BannerModel>> getBannerImages() async {
    final response = http.get(
      Uri.parse('https://api.y2y.com/api/xilumarket.banner/banners?group=index'),
    );
    return response.then((value) {
      final json = jsonDecode(value.body);
      final List<BannerModel> banners = [];
      for (final item in json['data']) {
        banners.add(BannerModel(id: item['id'], thumbImage: item['thumb_image']));
      }
      return banners;
    });
  }
}
