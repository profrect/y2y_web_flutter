import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../models/user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = false;

  void _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认退出'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              setState(() => _isLoading = true);
              
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              final cartProvider = Provider.of<CartProvider>(context, listen: false);
              
              await authProvider.logout();
              cartProvider.clearCart();
              
              setState(() => _isLoading = false);
              Fluttertoast.showToast(msg: '已退出登录');
              // ignore: use_build_context_synchronously
              Navigator.of(context).pushReplacementNamed('/');
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _navigateToLogin() {
    Navigator.of(context).pushNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('个人中心'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : authProvider.isLoggedIn && user != null
              ? _buildLoggedInContent(user)
              : _buildLoggedOutContent(),
    );
  }

  Widget _buildLoggedInContent(User user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          _buildUserInfoSection(user),
          const SizedBox(height: 30),
          _buildMenuSection(),
        ],
      ),
    );
  }

  Widget _buildUserInfoSection(User user) {
    return Column(
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: user.avatar,
              placeholder: (context, url) => const CircularProgressIndicator(),
              errorWidget: (context, url, error) => const Icon(Icons.person),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          user.username,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          user.email,
          style: const TextStyle(
            color: Colors.grey,
          ),
        ),
        if (user.phone.isNotEmpty)
          Column(
            children: [
              const SizedBox(height: 5),
              Text(
                user.phone,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildMenuSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(Icons.shopping_bag, '我的订单', () {
            Fluttertoast.showToast(msg: '我的订单功能开发中');
          }),
          _buildMenuItem(Icons.favorite, '我的收藏', () {
            Fluttertoast.showToast(msg: '我的收藏功能开发中');
          }),
          _buildMenuItem(Icons.location_on, '收货地址', () {
            Fluttertoast.showToast(msg: '收货地址功能开发中');
          }),
          _buildMenuItem(Icons.settings, '设置', () {
            Fluttertoast.showToast(msg: '设置功能开发中');
          }),
          _buildMenuItem(Icons.help_outline, '帮助与反馈', () {
            Fluttertoast.showToast(msg: '帮助与反馈功能开发中');
          }),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(15),
            child: ElevatedButton(
              onPressed: _handleLogout,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.red,
              ),
              child: const Text('退出登录'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                Icon(icon, color: Colors.grey),
                const SizedBox(width: 20),
                Text(title),
                const Spacer(),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildLoggedOutContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.person_outline,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            '您还未登录',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: _navigateToLogin,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 50),
              textStyle: const TextStyle(fontSize: 18),
            ),
            child: const Text('立即登录'),
          ),
        ],
      ),
    );
  }
}
