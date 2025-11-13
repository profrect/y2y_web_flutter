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

  // 数据
  List<BannerModel> bannerImages = [];
  List<Category> categories = [];
  List<Product> hotProducts = [];
  List<NewChange> news = [];
  List<DownChange> downs = [];

  // 状态
  bool isInitialLoading = true; // 页面首次加载（banner/cats/news）
  bool isLoadingHot = false; // 加载热门产品时的基本 loading
  bool isLoadingMore = false; // 分页加载标识
  bool hasMore = true;
  String? errorMessage;

  int? selectedCategoryId;
  int currentPage = 1;
  final int pageSize = 10;

  // 用于检测滚动到底部
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _initServicesAndLoad();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _initServicesAndLoad() async {
    await _performanceService.initialize();
    _performanceService.startPageAnalytics('HomeScreen');
    await _loadInitialData();
  }

  @override
  void dispose() {
    _performanceService.endPageAnalytics('HomeScreen');
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      isInitialLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _apiService.getBannerImages(),
        _apiService.getCategories(),
        _apiService.getChange(),
      ]);

      final fetchedBanners = results[0] as List<BannerModel>;
      final fetchedCategories = results[1] as List<Category>;
      final change = results[2] as Map<String, List>;
      final fetchedNews = change['news'] as List<NewChange>? ?? [];
      final fetchedDowns = change['downs'] as List<DownChange>? ?? [];

      setState(() {
        bannerImages = fetchedBanners;
        categories = fetchedCategories;
        news = fetchedNews;
        downs = fetchedDowns;

        if (categories.isNotEmpty) {
          selectedCategoryId = categories[0].id;
        }
      });

      // 加载默认分类的热门商品（若有分类）
      if (selectedCategoryId != null) {
        await _loadHotProducts(selectedCategoryId!, page: 1, replace: true);
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isInitialLoading = false;
        });
      }
    }
  }

  // 滚动监听：到达底部时触发加载更多
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = 200.0; // 离底部 200px 开始加载
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;

    if (current >= maxScroll - threshold &&
        !isLoadingMore &&
        hasMore &&
        !isLoadingHot) {
      // 加载下一页
      _loadHotProducts(
        selectedCategoryId!,
        page: currentPage + 1,
        replace: false,
      );
    }
  }

  // 分类点击
  void _onCategorySelected(int id) {
    if (selectedCategoryId == id) return;
    setState(() {
      selectedCategoryId = id;
      currentPage = 1;
      hasMore = true;
      hotProducts.clear();
      errorMessage = null;
    });
    _loadHotProducts(id, page: 1, replace: true);
  }

  // 加载热门商品（page 从 1 开始）
  Future<void> _loadHotProducts(
    int categoryId, {
    int page = 1,
    bool replace = false,
  }) async {
    try {
      if (page == 1 && !replace) {
        // 如果是强制刷新第一页，标识为基础加载
        setState(() {
          isLoadingHot = true;
        });
      } else if (!replace && page > 1) {
        setState(() {
          isLoadingMore = true;
        });
      } else {
        setState(() {
          isLoadingHot = true;
        });
      }

      final products = await _apiService.getHotProducts(
        categoryId,
        page: page,
        limit: pageSize,
      );

      if (!mounted) return;

      setState(() {
        if (page == 1 && replace) {
          hotProducts = products;
        } else if (page == 1) {
          // 初次加载或切换分类时覆盖
          hotProducts = products;
        } else {
          hotProducts.addAll(products);
        }

        currentPage = page;
        // 如果返回数量小于 pageSize，说明没有更多
        hasMore = products.length >= pageSize;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      // ignore: control_flow_in_finally
      if (!mounted) return;
      setState(() {
        isLoadingHot = false;
        isLoadingMore = false;
      });
    }
  }

  // 下拉刷新（可选）
  Future<void> _onRefresh() async {
    // 重新加载所有初始数据
    await _loadInitialData();
  }

  // ------------------- UI -------------------

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 左侧国家+flag（保留你原来的结构）
          Row(
            children: [
              const Text(
                '中国-香港',
                style: TextStyle(color: Color(0xFF353434), fontSize: 15),
              ),
              const SizedBox(width: 8),
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/icons/Frame.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
          // 右侧：订单+客服
          Row(
            children: [
              _topIconWithLabel('assets/icons/order-icon.png', '订单'),
              const SizedBox(width: 12),
              _topIconWithLabel('assets/icons/kf-icon.png', '客服'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topIconWithLabel(String asset, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF353434)),
        ),
      ],
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            side: const BorderSide(width: 0.50, color: Color(0xFFFF7634)),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                '时尚手包',
                style: TextStyle(color: Color(0xFF353434), fontSize: 14),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/icons/zxj.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 1,
                  height: 20,
                  color: Color(0xFFEAEAEC),
                  margin: const EdgeInsets.only(right: 12),
                ),
                const Text(
                  '搜索',
                  style: TextStyle(color: Color(0xFFFF7634), fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 分类栏（横向） - 包在 SliverToBoxAdapter 里使用固定高度的 SizedBox
  Widget _buildCategoryBar(double width) {
    if (categories.isEmpty) return const SizedBox.shrink();

    // 计算 item 宽度（4.5 个一行的近似）
    final itemWidth = (width - 64) / 4.5;

    return SizedBox(
      height: 120,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategoryId == category.id;
          return InkWell(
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
                                color: const Color(0xFFFF7634),
                                width: 2,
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
                          color: const Color(0x33FF7634),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: itemWidth,
                  child: Text(
                    category.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? const Color(0xFFFF7634)
                          : const Color(0xFF353434),
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemCount: categories.length,
      ),
    );
  }

  // 最新变化区：左右两个横向列表（每个有固定高度）
  Widget _buildNewsArea(double width) {
    final itemWidth = (width - 48) * 0.2;
    return SizedBox(
      height: 150,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: news.length,
                itemBuilder: (context, index) {
                  final newRow = news[index];
                  return Container(
                    width: itemWidth,
                    margin: const EdgeInsets.only(right: 10),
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
                              side: const BorderSide(
                                width: 1.0,
                                color: Color(0xFFEAEAEC),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: itemWidth,
                          child: Text(
                            newRow.brand.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF353434),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: itemWidth,
                          child: Text(
                            '${newRow.brand.totalCount}件上新',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF79828A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: downs.length,
                itemBuilder: (context, index) {
                  final d = downs[index];
                  return Container(
                    width: itemWidth,
                    margin: const EdgeInsets.only(right: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: itemWidth,
                          height: 92,
                          decoration: ShapeDecoration(
                            image: DecorationImage(
                              image: NetworkImage(d.thumbImageText),
                              fit: BoxFit.cover,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                              side: const BorderSide(
                                width: 1.0,
                                color: Color(0xFFEAEAEC),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: itemWidth,
                          child: Text(
                            '\$${d.salesPrice}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF353434),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: itemWidth,
                          child: Text(
                            '\$${d.downPrice}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFFF2D1E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 热门产品区（使用 SliverGrid 以避免嵌套滚动冲突）
  Widget _buildHotProductsSliver() {
    // 若初次加载且无数据则显示 loading
    if (isInitialLoading && hotProducts.isEmpty) {
      return SliverToBoxAdapter(
        child: SizedBox(
          height: 200,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }

    if (errorMessage != null && hotProducts.isEmpty) {
      return SliverToBoxAdapter(
        child: SizedBox(
          height: 200,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ),
        ),
      );
    }

    // SliverGrid for products
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          // 当有更多数据且 index 等于当前长度时，显示加载指示器（占位）
          if (index == hotProducts.length) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            );
          }
          final product = hotProducts[index];
          return _productCard(product);
        }, childCount: hasMore ? hotProducts.length + 1 : hotProducts.length),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
      ),
    );
  }

  Widget _productCard(Product product) {
    return Container(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 图片区域，保持固定比例
          Container(
            height: 166,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
              image: DecorationImage(
                image: NetworkImage(product.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF353434),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${product.price}',
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFFFF7634),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // 页面顶部的 section header，带右侧箭头 icon
  Widget _sectionHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF353434),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF79828A),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 20,
            height: 20,
            child: Image.asset('assets/icons/right.png', fit: BoxFit.cover),
          ),
        ],
      ),
    );
  }

  // 页面主体使用 CustomScrollView + Slivers，确保稳定的滚动和布局
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // 顶部空白/安全区
            SliverToBoxAdapter(child: const SizedBox(height: 12)),
            // top bar
            SliverToBoxAdapter(child: _topBar()),
            // search
            SliverToBoxAdapter(child: const SizedBox(height: 8)),
            SliverToBoxAdapter(child: _searchBar()),
            SliverToBoxAdapter(child: const SizedBox(height: 12)),
            // Banner carousel
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: BannerCarousel(bannerImages: bannerImages),
              ),
            ),
            SliverToBoxAdapter(child: const SizedBox(height: 16)),
            // 分类导航（固定高度）
            SliverToBoxAdapter(child: _buildCategoryBar(screenWidth)),
            SliverToBoxAdapter(child: const SizedBox(height: 8)),
            // 最新变化（固定高度）
            SliverToBoxAdapter(child: _sectionHeader('最新变化', '各种品类奢侈品供你挑选')),
            SliverToBoxAdapter(child: _buildNewsArea(screenWidth)),
            SliverToBoxAdapter(child: const SizedBox(height: 8)),
            // 热门推荐 Header
            SliverToBoxAdapter(child: _sectionHeader('热门推荐', '')),
            // 热门产品 grid（Sliver）
            _buildHotProductsSliver(),
            // 底部间距，避免最后一项被遮挡
            SliverToBoxAdapter(child: const SizedBox(height: 30)),
          ],
        ),
      ),
    );
  }
}
