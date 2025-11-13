import 'package:flutter/material.dart' hide Banner;
import 'package:y2y/models/down_change.dart';
import 'package:y2y/models/new_change.dart';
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
  List<Product> hotProducts = [];
  List<NewChange> news = [];
  List<DownChange> downs = [];

  bool isLoading = true;
  String? errorMessage;

  // 当前选中的分类ID，默认选中第一个
  int? selectedCategoryId;

  // 分页相关状态
  int _currentPage = 1;
  bool _isLoadingMore = false;
  bool _hasMoreData = true;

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
      // 并行加载除热门商品外的所有数据
      final futureResults = await Future.wait([
        _apiService.getBannerImages(),
        _apiService.getCategories(),
        _apiService.getChange(),
      ]);

      setState(() {
        bannerImages = futureResults[0] as List<BannerModel>;
        categories = futureResults[1] as List<Category>;
        final change = futureResults[2] as Map<String, List>;
        news = change['news'] as List<NewChange>;
        downs = change['downs'] as List<DownChange>;

        // 默认选中第一个分类并加载对应热门商品
        if (categories.isNotEmpty) {
          selectedCategoryId = categories[0].id;
          // 使用_loadHotProducts方法加载热门商品数据
          _loadHotProducts(categories[0].id, page: 1);
        } else {
          isLoading = false;
        }
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // 处理分类选中事件
  void _onCategorySelected(int categoryId) {
    setState(() {
      selectedCategoryId = categoryId;
      // 当分类切换时，重置页码并重新加载对应分类的热门商品
      _currentPage = 1;
      _isLoadingMore = false;
      _hasMoreData = true;
      // 清空现有数据，准备加载新分类的数据
      hotProducts.clear();
      _loadHotProducts(categoryId, page: 1);
    });
  }

  // 根据分类ID加载热门商品
  Future<void> _loadHotProducts(
    int categoryId, {
    int page = 1,
    bool isLoadMore = false,
  }) async {
    try {
      setState(() {
        if (!isLoadMore) {
          isLoading = true;
        } else {
          _isLoadingMore = true;
        }
      });

      // 调用API获取热门商品，传入分类ID
      final products = await _apiService.getHotProducts(
        categoryId,
        page: page,
        limit: 10,
      );

      setState(() {
        isLoading = false;
        _isLoadingMore = false;
        _currentPage = page;

        if (isLoadMore) {
          // 加载更多时，追加数据
          hotProducts.addAll(products);
        } else {
          // 初次加载或分类切换时，替换数据
          hotProducts = products;
        }

        // 判断是否还有更多数据（根据返回的商品数量是否小于请求的数量）
        _hasMoreData = products.length >= 10;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        _isLoadingMore = false;
        errorMessage = e.toString();
      });
    }
  }

  // 构建页面
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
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
                // SizedBox(height: 6),
                // 5、最新变化
                _newsProducts(),
                SizedBox(height: 16),
                // 6、热门商品
                _hotProducts(),
              ],
            ),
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
      height: 120, // 增加高度以避免底部溢出
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final itemWidth = (screenWidth - 64) / 4.5;

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = selectedCategoryId == category.id;

              return Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 10, right: 16),
                child: InkWell(
                  onTap: () => _onCategorySelected(category.id),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: itemWidth,
                            height: 75,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              image: DecorationImage(
                                image: NetworkImage(category.thumb_image_text),
                                fit: BoxFit.cover,
                              ),
                              border: isSelected
                                  ? Border.all(
                                      width: 2.0,
                                      color: const Color(0xFFFF7634),
                                    )
                                  : null,
                            ),
                          ),
                          if (isSelected)
                            Container(
                              width: itemWidth,
                              height: 75,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: const Color(0x33FF7634), // 半透明选中遮罩
                              ),
                            ),
                        ],
                      ),

                      SizedBox(height: 5),
                      SizedBox(
                        width: itemWidth,
                        child: Text(
                          category.name,
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? Color(0xFFFF7634)
                                : Color(0xFF353434),
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // 5.最新变化
  Widget _newsProducts() {
    // 获取屏幕宽度用于计算
    final screenWidth = MediaQuery.of(context).size.width;
    // 计算每个item的宽度，确保左右两侧一致
    final itemWidth = (screenWidth - 48) * 0.2; // 减少宽度比例并考虑间距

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
        SizedBox(
          height: 150,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              // 左侧新品区域
              Flexible(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8), // 统一间距
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: news.length,
                    itemBuilder: (context, index) {
                      final newRow = news[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: itemWidth,
                              height: 92,
                              decoration: ShapeDecoration(
                                image: DecorationImage(
                                  image: NetworkImage(newRow.brand.iconText),
                                  fit: BoxFit.cover,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                  side: BorderSide(
                                    width: 1.0,
                                    color: Color(0xFFEAEAEC),
                                  ), // 添加边框
                                ),
                              ),
                            ),
                            SizedBox(height: 8), // 统一高度
                            SizedBox(
                              width: itemWidth,
                              child: Text(
                                newRow.brand.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF353434),
                                  fontFamily: 'PingFang SC',
                                ),
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(height: 8), // 统一高度
                            SizedBox(
                              width: itemWidth,
                              child: Text(
                                '${newRow.brand.totalCount}件上新',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF79828A),
                                  fontFamily: 'PingFang SC',
                                ),
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              // 右侧降价区域
              Flexible(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8), // 统一间距
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: downs.length,
                    itemBuilder: (context, index) {
                      final downRow = downs[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: itemWidth,
                              height: 92,
                              decoration: ShapeDecoration(
                                image: DecorationImage(
                                  image: NetworkImage(downRow.thumbImageText),
                                  fit: BoxFit.cover,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                  side: BorderSide(
                                    width: 1.0,
                                    color: Color(0xFFEAEAEC),
                                  ), // 添加边框
                                ),
                              ),
                            ),
                            SizedBox(height: 8), // 统一高度
                            SizedBox(
                              width: itemWidth,
                              child: Text(
                                "\$${downRow.salesPrice}",
                                style: TextStyle(
                                  color: Color(0xFF353434),
                                  fontSize: 12,
                                  fontFamily: 'PingFang SC',
                                ),
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(height: 8), // 统一高度
                            SizedBox(
                              width: itemWidth,
                              child: Text(
                                "\$${downRow.downPrice}",
                                style: TextStyle(
                                  color: Color(0xFFFF2D1E),
                                  fontSize: 12,
                                  fontFamily: 'PingFang SC',
                                ),
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 热门产品
  Widget _hotProducts() {
    if (isLoading && hotProducts.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(errorMessage!),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 20,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '热门推荐',
                style: TextStyle(
                  color: Color(0xFF353434),
                  fontSize: 16,
                  fontFamily: 'PingFang SC',
                  fontWeight: FontWeight.w500,
                  height: 0.10,
                ),
                textAlign: TextAlign.start,
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        NotificationListener<ScrollNotification>(
          onNotification: (scrollNotification) {
            // 实现滚动加载更多功能
            if (scrollNotification is ScrollEndNotification &&
                scrollNotification.metrics.pixels ==
                    scrollNotification.metrics.maxScrollExtent) {
              // 到达列表底部时加载更多
              if (!_isLoadingMore &&
                  _hasMoreData &&
                  selectedCategoryId != null) {
                _currentPage++;
                _loadHotProducts(
                  selectedCategoryId!,
                  page: _currentPage,
                  isLoadMore: true,
                );
              }
            }
            return false;
          },
          child: GridView.builder(
            shrinkWrap: true, // 适应内容高度
            physics: NeverScrollableScrollPhysics(), // 禁用内部滚动，由父级控制
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 两列布局
              crossAxisSpacing: 12.0, // 列间距
              mainAxisSpacing: 16.0, // 行间距
              childAspectRatio: 0.75, // 子项宽高比
            ),
            itemCount: _hasMoreData
                ? hotProducts.length + 1
                : hotProducts.length,
            itemBuilder: (context, index) {
              // 显示加载更多的指示器
              if (index == hotProducts.length && _hasMoreData) {
                return Container(
                  padding: EdgeInsets.all(16),
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(),
                );
              }

              if (index >= hotProducts.length) {
                return null;
              }

              final product = hotProducts[index];
              return _productCard(product);
            },
          ),
        ),
      ],
    );
  }

  // 商品卡片
  Widget _productCard(Product product) {
    return Container(
      margin: EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min, // 使用最小空间
        children: [
          Container(
            width: 160,
            height: 166, // 减小图片容器高度
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Color(0xFFE5E5E5), width: 1),
              image: DecorationImage(
                image: NetworkImage(product.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Text(
            product.name,
            style: TextStyle(
              fontSize: 13, // 稍微减小字体
              fontWeight: FontWeight.w500,
              color: Color(0xFF353434),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '\$${product.price}',
            style: TextStyle(
              fontSize: 15, // 稍微减小字体
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF7634),
            ),
          ),
        ],
      ),
    );
  }
}
