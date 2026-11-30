
import 'package:flutter/material.dart';
import '../services/order_service.dart';
import 'order_tracking_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final Color purple = const Color(0xFF7C3DB5);

  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color background = const Color(0xFFFBF9FE);
  final Color borderColor = const Color(0xFFDCC5F2);
  final Color mutedText = const Color(0xFF81758F);

  List<Map<String, dynamic>> orders = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final result = await OrderService.getOrders();
      if (!mounted) return;

      setState(() {
        orders = result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][date.month - 1];

      return '$day $month ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  String orderNumber(Map<String, dynamic> order) {
    return order['order_number']?.toString() ??
        'Order #${order['id']}';
  }

  String productsName(Map<String, dynamic> order) {
    final items = order['items'];

    if (items is! List || items.isEmpty) {
      return 'No product details available';
    }

    return items.map((item) {
      return item['product_name']?.toString() ?? 'Product';
    }).join(', ');
  }

  int itemCount(Map<String, dynamic> order) {
    final items = order['items'];
    if (items is! List) return 0;

    return items.fold<int>(0, (total, item) {
      final quantity = item['quantity'];
      return total + (quantity is num ? quantity.toInt() : 0);
    });
  }

  double orderTotal(Map<String, dynamic> order) {
    final value = order['total'];
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  String displayStatus(String status) {
    final normalized = status.toLowerCase().trim();

    if (normalized == 'delivered' || normalized == 'completed') {
      return 'Completed';
    }

    return normalized
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) {
      if (word.isEmpty) return word;
      return '${word[0].toUpperCase()}${word.substring(1)}';
    }).join(' ');
  }

  Color statusColor(String status) {
    final value = status.toLowerCase();

    if (value == 'delivered' || value == 'completed') {
      return const Color(0xFF219653);
    }

    if (value == 'shipped' || value == 'out_for_delivery') {
      return const Color(0xFF2878D0);
    }

    if (value == 'cancelled' || value == 'canceled') {
      return const Color(0xFFE53935);
    }

    if (value == 'pending') {
      return const Color(0xFFE59A20);
    }

    return const Color(0xFF7C3DB5);
  }

  IconData statusIcon(String status) {
    final value = status.toLowerCase();

    if (value == 'delivered' || value == 'completed') {
      return Icons.check_circle_outline;
    }

    if (value == 'shipped' || value == 'out_for_delivery') {
      return Icons.local_shipping_outlined;
    }

    if (value == 'cancelled' || value == 'canceled') {
      return Icons.cancel_outlined;
    }

    return Icons.inventory_2_outlined;
  }

  String cashCollectionMessage(Map<String, dynamic> order) {
    final paymentType =
    (order['payment_type'] ?? '').toString().toLowerCase();

    if (paymentType != 'cash on delivery') {
      return 'Not applicable';
    }

    final collectionStatus =
    (order['cash_collection_status'] ?? '').toString().toLowerCase();

    if (collectionStatus == 'cash received by seller') {
      return 'Cash received by seller';
    }

    if (collectionStatus == 'cash not received') {
      return 'Cash not received';
    }

    if (collectionStatus == 'not applicable') {
      return 'Not applicable';
    }

    return 'Awaiting seller confirmation';
  }

  String paymentDisplayStatus(Map<String, dynamic> order) {
    final paymentStatus =
    (order['payment_status'] ?? '').toString().toLowerCase();

    final collectionStatus = cashCollectionMessage(order);

    if (collectionStatus == 'Cash received by seller' ||
        paymentStatus == 'paid') {
      return 'Paid';
    }

    if (collectionStatus == 'Cash not received') {
      return 'Pending';
    }

    if (paymentStatus == 'pending') {
      return 'Pending';
    }

    return displayStatus(
      paymentStatus.isEmpty ? 'Pending' : paymentStatus,
    );
  }

  Color paymentColor(Map<String, dynamic> order) {
    final status = paymentDisplayStatus(order).toLowerCase();

    if (status == 'paid') return const Color(0xFF219653);
    if (status == 'pending') return const Color(0xFFE59A20);

    return const Color(0xFF7C3DB5);
  }

  IconData paymentIcon(Map<String, dynamic> order) {
    final status = paymentDisplayStatus(order).toLowerCase();

    if (status == 'paid') return Icons.check_circle_outline;
    return Icons.pending_outlined;
  }

  Widget statusBadge({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void showOrderDetails(
      BuildContext context,
      Map<String, dynamic> order,
      ) {
    final status = displayStatus(
      order['status']?.toString() ?? 'Pending',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        final items = order['items'] is List
            ? order['items'] as List
            : [];

        final collectionMessage = cashCollectionMessage(order);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: lavender,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Order Details',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  detailRow('Order ID', orderNumber(order)),
                  detailRow('Order Date', formatDate(order['created_at'])),
                  detailRow('Products', productsName(order)),
                  detailRow('Items', '${itemCount(order)}'),
                  detailRow('Order Status', status),
                  detailRow(
                    'Payment Method',
                    order['payment_type']?.toString() ?? 'N/A',
                  ),
                  detailRow(
                    'Payment Status',
                    paymentDisplayStatus(order),
                  ),
                  if (collectionMessage != 'Not applicable') ...[
                    const SizedBox(height: 5),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: paymentColor(order).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: paymentColor(order).withOpacity(0.25),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            paymentIcon(order),
                            color: paymentColor(order),
                            size: 21,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cash Collection Status',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: darkPurple,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  collectionMessage,
                                  style: TextStyle(
                                    color: paymentColor(order),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Divider(height: 30, color: borderColor),
                  ...items.map((item) {
                    final quantity = item['quantity'] ?? 0;
                    final name = item['product_name'] ?? 'Product';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$name × $quantity',
                              style: const TextStyle(
                                color: Color(0xFF453A50),
                              ),
                            ),
                          ),
                          Text(
                            'Rs. ${item['subtotal'] ?? 0}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: darkPurple,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  Divider(height: 25, color: borderColor),
                  detailRow('Subtotal', 'Rs. ${order['subtotal'] ?? 0}'),
                  detailRow(
                    'Delivery Fee',
                    'Rs. ${order['delivery_fee'] ?? 0}',
                  ),
                  detailRow(
                    'Total Amount',
                    'Rs. ${orderTotal(order).toStringAsFixed(0)}',
                    isBold: true,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: purple,
                        side: BorderSide(color: borderColor),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget detailRow(
      String title,
      String value, {
        bool isBold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: mutedText),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: isBold ? purple : const Color(0xFF453A50),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void openTracking(
      BuildContext context,
      Map<String, dynamic> order,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderTrackingScreen(order: order),
      ),
    );
  }

  Widget orderCard(
      BuildContext context,
      Map<String, dynamic> order,
      ) {
    final status = order['status']?.toString() ?? 'Pending';
    final collectionMessage = cashCollectionMessage(order);

    return Container(
      margin: const EdgeInsets.only(bottom: 17),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.09),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  orderNumber(order),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: darkPurple,
                  ),
                ),
              ),
              Flexible(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    statusBadge(
                      label: displayStatus(status),
                      color: statusColor(status),
                      icon: statusIcon(status),
                    ),
                    statusBadge(
                      label: paymentDisplayStatus(order),
                      color: paymentColor(order),
                      icon: paymentIcon(order),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            productsName(order),
            style: TextStyle(
              color: mutedText,
              fontSize: 13,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: mutedText,
              ),
              const SizedBox(width: 6),
              Text(
                formatDate(order['created_at']),
                style: TextStyle(
                  color: mutedText,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                'Rs. ${orderTotal(order).toStringAsFixed(0)}',
                style: TextStyle(
                  color: purple,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          if (collectionMessage != 'Not applicable')
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: paymentColor(order).withOpacity(0.08),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: paymentColor(order).withOpacity(0.15),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    paymentIcon(order),
                    size: 17,
                    color: paymentColor(order),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      collectionMessage,
                      style: TextStyle(
                        color: paymentColor(order),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Divider(color: borderColor),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => openTracking(context, order),
                icon: const Icon(
                  Icons.local_shipping_outlined,
                  size: 17,
                ),
                label: const Text('Track Order'),
                style: TextButton.styleFrom(
                  foregroundColor: purple,
                ),
              ),
              TextButton.icon(
                onPressed: () => showOrderDetails(context, order),
                icon: const Icon(Icons.visibility_outlined, size: 17),
                label: const Text('View Details'),
                style: TextButton.styleFrom(
                  foregroundColor: purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget emptyOrders() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 55,
                color: purple,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No Orders Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your orders will appear here after you make a purchase.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedText),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          'My Orders',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkPurple,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: darkPurple,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadOrders,
            icon: const Icon(Icons.refresh),
            color: purple,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: isLoading
              ? Center(child: CircularProgressIndicator(color: purple))
              : error != null
              ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 50,
                    color: Colors.redAccent.shade100,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedText),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: loadOrders,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
              : orders.isEmpty
              ? emptyOrders()
              : RefreshIndicator(
            onRefresh: loadOrders,
            color: purple,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  'Your Order History',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'View and track your previous orders.',
                  style: TextStyle(
                    fontSize: 13,
                    color: mutedText,
                  ),
                ),
                const SizedBox(height: 20),
                ...orders.map(
                      (order) => orderCard(context, order),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
