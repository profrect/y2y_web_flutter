import 'package:flutter/material.dart' hide Banner;
import '../services/api_service.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../widgets/banner_carousel.dart';
import '../models/banner.dart';
import '../services/performance_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final PerformanceService _performanceService = PerformanceService();

  // 数据状态
  List<BannerModel> bannerImages = [];
  List<Category> categories = [];
  List<Product> recommendedProducts = [];
  List<Product> hotProducts = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _loadData();
  }

  Future<void> _initializeServices() async {
    await _performanceService.initialize();
    _performanceService.startPageAnalytics('HomeScreen');
  }

  @override
  void dispose() {
    _performanceService.endPageAnalytics('HomeScreen');
    super.dispose();
  }

  // 加载首页数据
  Future<void> _loadData() async {
    try {
      // 并行加载所有数据
      final futureResults = await Future.wait([
        _apiService.getBannerImages(),
        _apiService.getCategories(),
        _apiService.getRecommendedProducts(),
        _apiService.getHotProducts(),
      ]);

      setState(() {
        bannerImages = futureResults[0] as List<BannerModel>;
        categories = futureResults[1] as List<Category>;
        recommendedProducts = futureResults[2] as List<Product>;
        hotProducts = futureResults[3] as List<Product>;
        isLoading = true;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // 构建页面
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsetsDirectional.all(10),
        decoration: BoxDecoration(color: Colors.white),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // 1.顶部：左侧国家地址选择器，右侧订单、客服按钮
              _countrySelector(),
              // 2.搜索框
              _searchBar(),
              SizedBox(height: 16),
              // 3、轮播图
              BannerCarousel(bannerImages: bannerImages),
              SizedBox(height: 16),
              // 4、分类横向导航栏，可滑动
              _categoryNavigation(),
              SizedBox(height: 6),
              // 5、最新变化
              _newsProducts(),
            ],
          ),
        ),
      ),
    );
  }

  // 1.顶部：左侧国家地址选择器，右侧订单、客服按钮
  Widget _countrySelector() {
    return Container(
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center, // 修改为center实现垂直居中
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '中国-香港',
                style: TextStyle(
                  color: Color(0xFF353434),
                  fontSize: 15,
                  fontFamily: 'PingFang SC',
                  height: 0.11,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 14,
                height: 14,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/icons/Frame.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center, // 修改为center实现垂直居中
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/icons/order-icon.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '订单',
                    style: TextStyle(
                      color: Color(0xFF353434),
                      fontSize: 10,
                      fontFamily: 'PingFang SC',
                      height: 0.18,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/icons/kf-icon.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '客服',
                    style: TextStyle(
                      color: Color(0xFF353434),
                      fontSize: 10,
                      fontFamily: 'PingFang SC',
                      height: 0.18,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2.搜索框
  Widget _searchBar() {
    return Container(
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: ShapeDecoration(
                shape: RoundedRectangleBorder(
                  side: BorderSide(width: 0.50, color: Color(0xFFFF7634)),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '时尚手包',
                      style: TextStyle(
                        color: Color(0xFF353434),
                        fontSize: 14,
                        fontFamily: 'PingFang SC',
                        height: 0.12,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/icons/zxj.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      // 添加竖线分隔符
                      SizedBox(width: 8),
                      Container(
                        width: 1,
                        height: 20,
                        color: Color(0xFFEAEAEC),
                        margin: EdgeInsets.only(right: 12),
                      ),
                      Text(
                        '搜索',
                        style: TextStyle(
                          color: Color(0xFFFF7634),
                          fontSize: 14,
                          fontFamily: 'PingFang SC',
                          height: 0.12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 4.分类导航
  Widget _categoryNavigation() {
    if (categories.isEmpty) return SizedBox.shrink();

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 10, right: 16),
            child: Column(
              children: [
                Container(
                  width: 62,
                  height: 75,
                  decoration: ShapeDecoration(
                    image: DecorationImage(
                      image: NetworkImage(category.thumb_image_text),
                      fit: BoxFit.cover,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                SizedBox(height: 5),
                Text(category.name, style: TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }

  // 5.最新变化
  Widget _newsProducts() {
    return Column(
      children: [
        SizedBox(
          height: 20,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '最新变化',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF353434),
                      fontSize: 16,
                      fontFamily: 'PingFang SC',
                      height: 0.08,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '各种品类奢侈品供你挑选',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF79828A),
                      fontSize: 10,
                      fontFamily: 'PingFang SC',
                      height: 0.18,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(),
                    child: Image.asset(
                      'assets/icons/right.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
      ],
    );
  }
}
