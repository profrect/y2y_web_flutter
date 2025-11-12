import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  String _selectedStatus = '全部';

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    orderProvider.loadOrders();
  }

  List<dynamic> _getFilteredOrders(OrderProvider orderProvider) {
    if (_selectedStatus == '全部') {
      return orderProvider.orders;
    }
    return orderProvider.getOrdersByStatus(_selectedStatus);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final filteredOrders = _getFilteredOrders(orderProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的订单'),
        centerTitle: true,
      ),
      body: !authProvider.isLoggedIn
          ? _buildNotLoggedInView()
          : orderProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    _buildStatusFilter(),
                    Expanded(
                      child: filteredOrders.isEmpty
                          ? _buildEmptyView()
                          : ListView.builder(
                              itemCount: filteredOrders.length,
                              itemBuilder: (context, index) {
                                final order = filteredOrders[index];
                                return _buildOrderCard(order);
                              },
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildNotLoggedInView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text('请先登录查看订单'),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushNamed('/login'),
            child: const Text('立即登录'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter() {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final statuses = ['全部', ...orderProvider.getOrderStatuses()];

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        itemBuilder: (context, index) {
          final status = statuses[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedStatus = status;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Text(
                status,
                style: TextStyle(
                  color: _selectedStatus == status ? Colors.blue : Colors.grey,
                  fontWeight: _selectedStatus == status
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    final firstItem = order.items.first;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      elevation: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(order.formattedDateTime),
                Text(
                  order.status,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(15),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pushNamed('/order_detail', arguments: {
                  'orderId': order.id,
                });
              },
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: CachedNetworkImage(
                      imageUrl: firstItem.product.images.isNotEmpty
                          ? firstItem.product.images[0]
                          : 'https://picsum.photos/200',
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          const CircularProgressIndicator(),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.image),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          firstItem.product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '￥${firstItem.product.price.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.red),
                            ),
                            Text('x${firstItem.quantity}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (order.items.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                '还有 ${order.items.length - 1} 件商品',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('共 ${order.items.length} 件商品'),
                Text(
                  '合计: ${order.formattedTotalAmount}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/order_detail', arguments: {
                      'orderId': order.id,
                    });
                  },
                  child: const Text('查看详情'),
                ),
                const SizedBox(width: 10),
                if (order.status == '待付款')
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/payment', arguments: {
                        'orderId': order.id,
                        'amount': order.totalAmount,
                      });
                    },
                    child: const Text('去支付'),
                  ),
                if (order.status == '待收货')
                  ElevatedButton(
                    onPressed: () {
                      _confirmReceipt(order.id);
                    },
                    child: const Text('确认收货'),
                  ),
                if (order.status == '已完成')
                  ElevatedButton(
                    onPressed: () {
                      Fluttertoast.showToast(msg: '评价功能开发中');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    child: const Text('去评价'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          Text(
            _selectedStatus == '全部' ? '暂无订单' : '暂无$_selectedStatus订单',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushNamed('/'),
            child: const Text('去购物'),
          ),
        ],
      ),
    );
  }

  void _confirmReceipt(String orderId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认收货'),
        content: const Text('确认已收到商品吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final orderProvider = Provider.of<OrderProvider>(context, listen: false);
              await orderProvider.updateOrderStatus(orderId, '已完成');
              Fluttertoast.showToast(msg: '确认收货成功');
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
}
