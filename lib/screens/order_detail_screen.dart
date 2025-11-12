import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../providers/order_provider.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required String orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  String? _orderId;
  dynamic _order;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _orderId = args['orderId'];
      _loadOrderDetail();
    }
  }

  Future<void> _loadOrderDetail() async {
    if (_orderId == null) return;
    
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    _order = orderProvider.getOrderById(_orderId!);
    
    if (_order == null) {
      await orderProvider.loadOrders();
      _order = orderProvider.getOrderById(_orderId!);
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('订单详情')),
        body: const Center(child: Text('订单不存在')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('订单详情'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildOrderStatusCard(),
            _buildShippingInfoCard(),
            _buildOrderItemsCard(),
            _buildOrderInfoCard(),
            _buildPaymentInfoCard(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildOrderStatusCard() {
    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('订单状态'),
                Text(
                  _order.status,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            // ignore: deprecated_member_use
            Divider(color: Colors.grey.withOpacity(0.3)),
            const SizedBox(height: 15),
            Row(
              children: [
                const Text('订单编号：'),
                Expanded(
                  child: Text(
                    _order.id,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('创建时间：'),
                Text(_order.formattedDateTime),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShippingInfoCard() {
    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.blue),
                const SizedBox(width: 10),
                const Text('收货信息'),
              ],
            ),
            const SizedBox(height: 15),
            Text('收件人：${_order.shippingInfo.name}'),
            const SizedBox(height: 10),
            Text('手机号：${_order.shippingInfo.phone}'),
            const SizedBox(height: 10),
            Text('收货地址：${_order.shippingInfo.address}'),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemsCard() {
    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('商品信息'),
            const SizedBox(height: 15),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _order.items.length,
              itemBuilder: (context, index) {
                final item = _order.items[index];
                return _buildOrderItem(item, index == _order.items.length - 1);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(dynamic item, bool isLast) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: CachedNetworkImage(
                imageUrl: item.product.images.isNotEmpty
                    ? item.product.images[0]
                    : 'https://picsum.photos/200',
                fit: BoxFit.cover,
                placeholder: (context, url) => const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.image),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.selectedColor != null || item.selectedSize != null)
                    Text(
                      '${item.selectedColor ?? ''} ${item.selectedSize ?? ''}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '￥${item.product.price.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.red),
                      ),
                      Text('x${item.quantity}'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!isLast)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(color: Colors.grey, thickness: 0.5),
          ),
      ],
    );
  }

  Widget _buildOrderInfoCard() {
    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('订单信息'),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('商品总价'),
                Text('￥${(_order.totalAmount - 10).toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('运费'),
                Text('￥10.00'),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('优惠券'),
                Text('-￥0.00'),
              ],
            ),
            const SizedBox(height: 15),
            // ignore: deprecated_member_use
            Divider(color: Colors.grey.withOpacity(0.3)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('实付款'),
                Text(
                  '￥${_order.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfoCard() {
    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('支付信息'),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('支付方式'),
                Text(_order.paymentMethod ?? '待支付'),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('支付时间'),
                Text(_order.paymentTime ?? '待支付'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        // ignore: deprecated_member_use
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.3))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Text('实付款：'),
          Text(
            '￥${_order.totalAmount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(width: 20),
          if (_order.status == '待付款')
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('/payment', arguments: {
                  'orderId': _order.id,
                  'amount': _order.totalAmount,
                });
              },
              child: const Text('去支付'),
            ),
          if (_order.status == '待收货')
            ElevatedButton(
              onPressed: () {
                _confirmReceipt();
              },
              child: const Text('确认收货'),
            ),
          if (_order.status == '已完成')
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
    );
  }

  void _confirmReceipt() {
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
              await orderProvider.updateOrderStatus(_order.id, '已完成');
              Fluttertoast.showToast(msg: '确认收货成功');
              // 刷新页面
              _loadOrderDetail();
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
}
