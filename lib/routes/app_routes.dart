import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../screens/home_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/order_list_screen.dart';
import '../screens/order_detail_screen.dart';
import '../screens/payment_screen.dart';
import '../screens/search_screen.dart';
import '../providers/auth_provider.dart';
import '../screens/settings_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();
class AppRoutes {
  static GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return Scaffold(
            body: child,
            bottomNavigationBar: const CustomBottomNavBar(),
          );
        },
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(
            path: '/cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ProductDetailScreen(productId: int.tryParse(id) ?? 0);
        },
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // 订单相关路由
      GoRoute(
        path: '/order_list',
        builder: (context, state) => const OrderListScreen(),
      ),
      GoRoute(
        path: '/order_detail/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return OrderDetailScreen(orderId: id);
        },
      ),
      GoRoute(
        path: '/payment',
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/follow',
        builder: (context, state) => const OrderListScreen(),
      ),
    ],
    redirect: (context, state) {
      // 根据认证状态进行路由重定向
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      // 如果用户未登录且不是在登录或注册页面，则重定向到登录页
      // final isLoggedIn = authProvider.isLoggedIn;
      // final isLoginPage = state.matchedLocation == '/login';
      // final isRegisterPage = state.matchedLocation == '/register';
      
      // if (!isLoggedIn && !isLoginPage && !isRegisterPage) {
      //   return '/login';
      // }
      
      // 如果用户已登录且在登录页，则重定向到首页
      // if (isLoggedIn && isLoginPage) {
        return '/';
      // }
      
      // 其他情况不进行重定向
      // return null;
    },
  );
}

class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({super.key});

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  @override
  Widget build(BuildContext context) {
    // 在每次build时重新计算当前索引，确保UI与路由状态同步
    final currentIndex = _getCurrentIndex(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // 底部导航容器 - 优化阴影显示
        Container(
          height: 83,
          margin: const EdgeInsets.only(top: 8), // 为阴影留出空间
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(19),
              topRight: Radius.circular(19),
            ),
            child: Container(
              padding: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade300, width: 0.6),
                ),
                // 优化阴影，使用更明显的颜色和合适的偏移
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: const Color(0x3FBBC3DE).withOpacity(0.8),
                    blurRadius: 20,
                    offset: const Offset(0, 5), // 向上偏移以增强显示效果
                    spreadRadius: 4, // 增加阴影扩散
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    context,
                    index: 0,
                    currentIndex: currentIndex,
                    icon: 'assets/icons/sy.svg',
                    activeIcon: 'assets/icons/sy_u.svg',
                    label: '首页',
                    route: '/',
                  ),
                  _buildNavItem(
                    context,
                    index: 1,
                    currentIndex: currentIndex,
                    icon: 'assets/icons/hc.svg',
                    activeIcon: 'assets/icons/hc-u.svg',
                    label: '货仓',
                    route: '/cart',
                  ),
                  const SizedBox(width: 70), // 中间按钮占位
                  _buildNavItem(
                    context,
                    index: 2,
                    currentIndex: currentIndex,
                    icon: 'assets/icons/gz.svg',
                    activeIcon: 'assets/icons/gz-u.svg',
                    label: '关注',
                    route: '/follow',
                  ),
                  _buildNavItem(
                    context,
                    index: 3,
                    currentIndex: currentIndex,
                    icon: 'assets/icons/my.svg',
                    activeIcon: 'assets/icons/my-u.svg',
                    label: '我的',
                    route: '/profile',
                  ),
                ],
              ),
            ),
          ),
        ),

        // 优化凸起效果
        Positioned(
          top: -5, // 增加凸起高度
          left: 0,
          right: 0,
          child: Center(
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('发布功能即将上线')));
              },
              child: Container(
                width: 48, // 增大按钮尺寸
                height: 48,
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [Color(0xFFFFD562), Color(0xFFFF8F26)],
                  ),
                  shape: const OvalBorder(),
                ),
                // 美化文字样式
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '闲置\n出售',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required int currentIndex,
    required String icon,
    required String activeIcon,
    required String label,
    required String route,
  }) {
    final isActive = index == currentIndex;
    return GestureDetector(
      onTap: () {
        // 直接导航到目标路由
        final router = GoRouter.of(context);
        // 确保导航成功后更新UI
        router.go(route);
        // 强制刷新UI以确保激活状态正确更新
        setState(() {});
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8), // 增加图标点击区域
            child: SvgPicture.asset(
              isActive ? activeIcon : icon,
              width: 22,
              height: 22,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFFFF7634) : Colors.grey,
              fontSize: 12,
              fontWeight: isActive
                  ? FontWeight.w600
                  : FontWeight.normal, // 激活状态加粗
            ),
          ),
        ],
      ),
    );
  }

  int _getCurrentIndex(BuildContext context) {
    try {
      final location = GoRouter.of(
        context,
      ).routerDelegate.currentConfiguration.uri.toString();
      if (location == '/') return 0;
      if (location == '/cart') return 1;
      if (location.startsWith('/order_list')) return 2;
      if (location == '/profile') return 3;
    } catch (e) {
      // 捕获可能的异常，确保始终返回有效的整数值
    }
    return 0;
  }
}
