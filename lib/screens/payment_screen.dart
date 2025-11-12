import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../services/payment_service.dart';
import '../providers/order_provider.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _orderId;
  double? _amount;
  List<Map<String, dynamic>> _paymentMethods = [];
  String? _selectedPaymentMethodId;
  bool _isLoading = true;
  bool _isProcessing = false;

  final PaymentService _paymentService = PaymentService();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _orderId = args['orderId'];
      _amount = args['amount'];
      _loadPaymentMethods();
    }
  }

  Future<void> _loadPaymentMethods() async {
    try {
      _paymentMethods = await _paymentService.getPaymentMethods();
      if (_paymentMethods.isNotEmpty) {
        _selectedPaymentMethodId = _paymentMethods[0]['id'];
      }
    } catch (e) {
      Fluttertoast.showToast(msg: '加载支付方式失败');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('支付订单'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildOrderSummaryCard(),
            _buildPaymentMethodsCard(),
            _buildPaymentQrCodeCard(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildOrderSummaryCard() {
    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('订单金额'),
                Text('支付方式'),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '￥${_amount?.toStringAsFixed(2) ?? '0.00'}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                Text(
                  _getSelectedPaymentMethodName(),
                  style: const TextStyle(color: Colors.blue),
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
                    _orderId ?? '',
                    style: const TextStyle(color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsCard() {
    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('选择支付方式'),
            const SizedBox(height: 15),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _paymentMethods.length,
              itemBuilder: (context, index) {
                final method = _paymentMethods[index];
                return _buildPaymentMethodItem(method);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodItem(Map<String, dynamic> method) {
    final isSelected = _selectedPaymentMethodId == method['id'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethodId = method['id'];
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          border: Border.all(
            // ignore: deprecated_member_use
            color: isSelected ? Colors.blue : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.only(bottom: 15),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  method['name'].substring(0, 1),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method['name']),
                  Text(
                    method['description'],
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Radio(
              value: method['id'],
              // ignore: deprecated_member_use
              groupValue: _selectedPaymentMethodId,
              // ignore: deprecated_member_use
              onChanged: (value) {
                setState(() {
                  _selectedPaymentMethodId = value as String;
                });
              },
              activeColor: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentQrCodeCard() {
    if (_selectedPaymentMethodId == null) return Container();

    final qrCodeUrl = _paymentService.generatePaymentQrCodeUrl(_orderId!, _amount!);

    return Card(
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('扫描二维码支付'),
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CachedNetworkImage(
                  imageUrl: qrCodeUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const CircularProgressIndicator(),
                  errorWidget: (context, url, error) => const Icon(Icons.qr_code),
                ),
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              '请在30分钟内完成支付',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            Text(
              '支付金额：￥${_amount?.toStringAsFixed(2) ?? '0.00'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '支付金额：',
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            '￥${_amount?.toStringAsFixed(2) ?? '0.00'}',
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          ElevatedButton(
            onPressed: _isProcessing ? null : _handlePayment,
            child: _isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text('确认支付'),
          ),
        ],
      ),
    );
  }

  String _getSelectedPaymentMethodName() {
    if (_selectedPaymentMethodId == null) return '';
    final method = _paymentMethods.firstWhere(
      (method) => method['id'] == _selectedPaymentMethodId,
      orElse: () => {},
    );
    return method['name'] ?? '';
  }

  Future<void> _handlePayment() async {
    if (_selectedPaymentMethodId == null || _orderId == null || _amount == null) {
      Fluttertoast.showToast(msg: '请选择支付方式');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final paymentMethod = _paymentMethods.firstWhere(
        (method) => method['id'] == _selectedPaymentMethodId,
      );

      final result = await _paymentService.processPayment(
        orderId: _orderId!,
        amount: _amount!,
        paymentMethodId: _selectedPaymentMethodId!,
        paymentMethodName: paymentMethod['name'],
      );

      if (result['status'] == 'success') {
        // 更新订单状态
        // ignore: use_build_context_synchronously
        final orderProvider = Provider.of<OrderProvider>(context, listen: false);
                    await orderProvider.updateOrderStatus(_orderId!, '待发货');

        // 显示支付成功对话框
        showDialog(
          // ignore: use_build_context_synchronously
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('支付成功'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 60),
                const SizedBox(height: 15),
                Text('支付金额：￥${_amount?.toStringAsFixed(2) ?? '0.00'}'),
                Text('支付方式：${paymentMethod['name']}'),
                Text('交易单号：${result['transactionId']}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(); // 返回订单列表
                },
                child: const Text('查看订单'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/');
                },
                child: const Text('继续购物'),
              ),
            ],
          ),
        );
      } else {
        Fluttertoast.showToast(msg: result['message']);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: '支付失败，请稍后重试');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }
}
