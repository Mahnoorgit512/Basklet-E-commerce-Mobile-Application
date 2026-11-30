
import 'package:flutter/material.dart';
import '../services/order_service.dart';

class OrderTrackingScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderTrackingScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  // BASKLET purple/lavender theme
  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color background = const Color(0xFFFBF9FE);
  final Color borderColor = const Color(0xFFDCC5F2);
  final Color mutedText = const Color(0xFF81758F);

  Map<String, dynamic>? tracking;
  Map<String, dynamic>? latestOrder;

  List<Map<String, dynamic>> events = [];

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadTracking();
  }

  int get orderId {
    final value = widget.order['id'] ?? widget.order['order_id'];

    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Future<void> loadTracking() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      if (orderId <= 0) {
        throw Exception('Invalid order ID.');
      }

      // Load tracking information.
      final response = await OrderService.getTracking(orderId);

      final rawEvents = response['events'];

      if (rawEvents is! List) {
        throw Exception('Invalid tracking events.');
      }

      final loadedEvents = rawEvents.map((event) {
        return Map<String, dynamic>.from(event);
      }).toList();

      loadedEvents.sort((a, b) {
        final first = DateTime.tryParse(
          a['created_at']?.toString() ?? '',
        );

        final second = DateTime.tryParse(
          b['created_at']?.toString() ?? '',
        );

        if (first == null && second == null) return 0;
        if (first == null) return -1;
        if (second == null) return 1;

        return first.compareTo(second);
      });

      // Fetch the latest order status separately.
      // This keeps the displayed status in sync with My Orders.
      Map<String, dynamic>? freshOrder;

      try {
        freshOrder = await OrderService.getOrder(orderId);
      } catch (_) {
        // Tracking can still be displayed if this request fails.
        freshOrder = null;
      }

      if (!mounted) return;

      setState(() {
        tracking = response;
        events = loadedEvents;
        latestOrder = freshOrder;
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
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ][date.month - 1];

      return '$day $month ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  String formatTime(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    } catch (_) {
      return '';
    }
  }

  String displayStatus(String status) {
    return status
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) {
      if (word.isEmpty) return word;

      return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    })
        .join(' ');
  }

  Color statusColor(String status) {
    final value = status.toLowerCase();

    if (value == 'delivered') {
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

    return purple;
  }

  IconData statusIcon(String status) {
    final value = status.toLowerCase();

    if (value.contains('deliver')) {
      return Icons.local_shipping_outlined;
    }

    if (value.contains('ship')) {
      return Icons.local_shipping_outlined;
    }

    if (value.contains('cancel')) {
      return Icons.cancel_outlined;
    }

    if (value.contains('process') || value.contains('confirm')) {
      return Icons.inventory_2_outlined;
    }

    if (value.contains('pending')) {
      return Icons.hourglass_empty;
    }

    return Icons.check_circle_outline;
  }

  String get orderNumber {
    return tracking?['order_number']?.toString() ??
        latestOrder?['order_number']?.toString() ??
        widget.order['order_number']?.toString() ??
        'Order #$orderId';
  }

  // Prefer the freshly fetched order status.
  // Fall back to tracking response, then the original order.
  String get currentStatus {
    return latestOrder?['status']?.toString() ??
        tracking?['current_status']?.toString() ??
        widget.order['status']?.toString() ??
        'Pending';
  }

  double get total {
    final value = latestOrder?['total'] ?? widget.order['total'];

    if (value is num) return value.toDouble();

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  String get productNames {
    final items = widget.order['items'];

    if (items is! List || items.isEmpty) {
      return 'Order details';
    }

    return items.map((item) {
      return item['product_name']?.toString() ?? 'Product';
    }).join(', ');
  }

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: borderColor, width: 0.8),
      boxShadow: [
        BoxShadow(
          color: purple.withOpacity(0.09),
          blurRadius: 13,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget buildOrderSummary() {
    final color = statusColor(currentStatus);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            orderNumber,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: mutedText,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Placed on ${formatDate(tracking?['created_at'] ?? widget.order['created_at'])}',
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: borderColor),
          const SizedBox(height: 14),
          Text(
            'Order Items',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: mutedText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            productNames,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF40364A),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 14,
                ),
              ),
              Text(
                'Rs. ${total.toStringAsFixed(0)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: purple,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: borderColor),
          const SizedBox(height: 12),
          Text(
            'Current Order Status',
            style: TextStyle(
              color: mutedText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.18)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  statusIcon(currentStatus),
                  size: 17,
                  color: color,
                ),
                const SizedBox(width: 8),
                Text(
                  displayStatus(currentStatus),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.update,
                size: 15,
                color: mutedText,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Last updated: ${formatDate(tracking?['updated_at'])} ${formatTime(tracking?['updated_at'])}',
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildTimeline() {
    if (events.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: cardDecoration(),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.hourglass_empty,
                size: 32,
                color: purple,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'No tracking events available yet.',
              style: TextStyle(
                color: mutedText,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Column(
        children: List.generate(events.length, (index) {
          final event = events[index];

          final status = event['status']?.toString() ?? 'Update';
          final description = event['description']?.toString() ?? '';

          final isLast = index == events.length - 1;
          final color = statusColor(status);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 38,
                child: Column(
                  children: [
                    Container(
                      width: isLast ? 38 : 34,
                      height: isLast ? 38 : 34,
                      decoration: BoxDecoration(
                        color: isLast ? purple : lavender,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isLast ? purple : borderColor,
                        ),
                        boxShadow: isLast
                            ? [
                          BoxShadow(
                            color: purple.withOpacity(0.20),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ]
                            : [],
                      ),
                      child: Icon(
                        statusIcon(status),
                        size: 19,
                        color: isLast ? Colors.white : purple,
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: description.isNotEmpty ? 95 : 75,
                        color: borderColor,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    bottom: isLast ? 0 : 25,
                  ),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isLast ? lavender.withOpacity(0.65) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: isLast
                        ? Border.all(color: borderColor)
                        : Border.all(color: const Color(0xFFF1EAF7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              displayStatus(status),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isLast ? darkPurple : const Color(0xFF40364A),
                              ),
                            ),
                          ),
                          if (isLast)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: purple.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'LATEST',
                                style: TextStyle(
                                  color: purple,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 13,
                            color: mutedText,
                            height: 1.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 13,
                            color: color,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              '${formatDate(event['created_at'])}  ${formatTime(event['created_at'])}',
                              style: TextStyle(
                                fontSize: 12,
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 38,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to load tracking information',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF54218B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedText),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: loadTracking,
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Retry'),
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
          'Track Order',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkPurple,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: darkPurple,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadTracking,
            icon: Icon(Icons.refresh, color: purple),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(color: purple),
      )
          : error != null
          ? buildError()
          : RefreshIndicator(
        onRefresh: loadTracking,
        color: purple,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildOrderSummary(),
              const SizedBox(height: 25),
              Text(
                'Tracking Progress',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Follow the latest updates for your order',
                style: TextStyle(
                  fontSize: 12,
                  color: mutedText,
                ),
              ),
              const SizedBox(height: 18),
              buildTimeline(),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: lavender.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: purple,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tracking updates are displayed from the latest information saved by BASKLET.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: darkPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
