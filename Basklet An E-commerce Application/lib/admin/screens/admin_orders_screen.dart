
import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class AdminOrdersScreen extends StatefulWidget {
  final String initialFilter;

  const AdminOrdersScreen({
    super.key,
    this.initialFilter = 'all',
  });

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  static const Color purple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color background = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  final TextEditingController searchController = TextEditingController();

  List<dynamic> orders = [];

  bool isLoading = true;
  String? errorMessage;

  String selectedStatus = 'all';
  String selectedPaymentStatus = 'all';

  int currentPage = 1;
  final int pageSize = 10;
  int totalOrders = 0;
  int totalPages = 1;

  final List<String> orderStatuses = [
    'Pending',
    'Confirmed',
    'Processing',
    'Shipped',
    'Out for Delivery',
    'Delivered',
    'Rejected',
    'Partially Completed',
    'Partially Rejected',
    'Partially Delivered',
    'Partially Shipped',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.initialFilter;
    loadOrders();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadOrders() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await AdminService.getOrders(
        search: searchController.text,
        status: selectedStatus,
        paymentStatus: selectedPaymentStatus,
        page: currentPage,
        pageSize: pageSize,
      );

      if (!mounted) return;

      setState(() {
        orders = List<dynamic>.from(response['items'] ?? []);
        totalOrders = response['total'] ?? 0;
        totalPages = response['total_pages'] ?? 1;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  void applyFilters() {
    currentPage = 1;
    loadOrders();
  }

  String formatMoney(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '0') ?? 0;
    return 'Rs. ${amount.toStringAsFixed(2)}';
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      return '${date.day}/${date.month}/${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value.toString();
    }
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'processing':
        return Colors.cyan.shade800;
      case 'shipped':
        return Colors.indigo;
      case 'out for delivery':
        return purple;
      case 'delivered':
        return Colors.green;
      case 'rejected':
      case 'cancelled':
        return Colors.red;
      case 'partially completed':
      case 'partially delivered':
        return Colors.teal;
      case 'partially rejected':
        return Colors.deepOrange;
      case 'partially shipped':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  Color paymentColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Widget statusBadge(String status) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: color.withOpacity(0.16),
        ),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget paymentBadge(String status) {
    final color = paymentColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: color.withOpacity(0.16),
        ),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget filterDropdown({
    required String label,
    required String value,
    required List<String> options,
    required Function(String?) onChanged,
  }) {
    return SizedBox(
      width: 210,
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: mutedText,
            fontSize: 13,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: purple,
              width: 1.5,
            ),
          ),
        ),
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Text(
              option == 'all' ? 'All' : option,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget buildOrderCard(Map<String, dynamic> order) {
    final status = order['status']?.toString() ?? 'Unknown';
    final paymentStatus =
        order['payment_status']?.toString() ?? 'Pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.055),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openOrderDetails(order['id']),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 430;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 43,
                          height: 43,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFF0E5FF),
                                Color(0xFFE5D1FA),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            color: darkPurple,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order['order_number']?.toString() ?? '-',
                                style: const TextStyle(
                                  color: darkPurple,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                order['customer_name']?.toString() ?? '-',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Align(
                            alignment: Alignment.topRight,
                            child: statusBadge(status),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Row(
                      children: [
                        Icon(
                          Icons.phone_outlined,
                          size: 15,
                          color: mutedText,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            order['phone']?.toString() ?? '-',
                            style: const TextStyle(
                              color: mutedText,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 13),
                      child: Divider(
                        height: 1,
                        color: Color(0xFFEFE7F5),
                      ),
                    ),
                    if (compact) ...[
                      Text(
                        formatMoney(order['total']),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: darkPurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.payment_outlined,
                            size: 15,
                            color: mutedText,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              order['payment_type']?.toString() ?? '-',
                              style: const TextStyle(
                                color: mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          paymentBadge(paymentStatus),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: mutedText,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              formatDate(order['created_at']),
                              style: const TextStyle(
                                color: mutedText,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: purple,
                          ),
                        ],
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ORDER TOTAL',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: mutedText,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  formatMoney(order['total']),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: darkPurple,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'PAYMENT',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: mutedText,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                paymentBadge(paymentStatus),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.payment_outlined,
                            size: 15,
                            color: mutedText,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              order['payment_type']?.toString() ?? '-',
                              style: const TextStyle(
                                color: mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            formatDate(order['created_at']),
                            style: const TextStyle(
                              color: mutedText,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 13),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'View order details',
                            style: TextStyle(
                              color: purple,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: purple,
                            size: 15,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openOrderDetails(dynamic id) async {
    if (id == null) return;

    final orderId = int.tryParse(id.toString());
    if (orderId == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return OrderDetailsDialog(
          orderId: orderId,
          formatMoney: formatMoney,
          formatDate: formatDate,
          statusBadge: statusBadge,
          statusColor: statusColor,
          paymentBadge: paymentBadge,
          onUpdated: loadOrders,
        );
      },
    );
  }

  Widget buildPagination() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          IconButton(
            onPressed: currentPage > 1
                ? () {
              setState(() => currentPage--);
              loadOrders();
            }
                : null,
            style: IconButton.styleFrom(
              backgroundColor: currentPage > 1
                  ? lavender
                  : Colors.grey.shade100,
              foregroundColor: purple,
            ),
            icon: const Icon(Icons.chevron_left),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Page $currentPage of $totalPages',
              style: const TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            onPressed: currentPage < totalPages
                ? () {
              setState(() => currentPage++);
              loadOrders();
            }
                : null,
            style: IconButton.styleFrom(
              backgroundColor: currentPage < totalPages
                  ? lavender
                  : Colors.grey.shade100,
              foregroundColor: purple,
            ),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget buildSearchField() {
    return TextField(
      controller: searchController,
      onSubmitted: (_) => applyFilters(),
      decoration: InputDecoration(
        hintText: 'Search order number, customer or phone...',
        hintStyle: const TextStyle(
          color: Color(0xFFA69AAF),
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: purple,
        ),
        suffixIcon: IconButton(
          onPressed: applyFilters,
          icon: const Icon(
            Icons.arrow_forward_rounded,
            color: purple,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: purple,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 85,
            height: 85,
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 42,
              color: purple,
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'No orders found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Try changing your search or filters.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 45,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: loadOrders,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth < 600 ? 14.0 : 24.0;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        elevation: 0,
        foregroundColor: Colors.white,
        backgroundColor: purple,
        title: Text(
          selectedStatus == 'Pending'
              ? 'Pending Orders'
              : 'Order Management',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadOrders,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              20,
              horizontalPadding,
              8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Orders',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'View and manage customer orders.',
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                buildSearchField(),
                const SizedBox(height: 13),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    filterDropdown(
                      label: 'Order status',
                      value: selectedStatus,
                      options: ['all', ...orderStatuses],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => selectedStatus = value);
                        applyFilters();
                      },
                    ),
                    filterDropdown(
                      label: 'Payment status',
                      value: selectedPaymentStatus,
                      options: ['all', 'Pending', 'Paid'],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => selectedPaymentStatus = value);
                        applyFilters();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 5,
                  children: [
                    Text(
                      '$totalOrders orders found',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: darkPurple,
                        fontSize: 13,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        searchController.clear();

                        setState(() {
                          selectedStatus = 'all';
                          selectedPaymentStatus = 'all';
                          currentPage = 1;
                        });

                        loadOrders();
                      },
                      icon: const Icon(
                        Icons.filter_alt_off_rounded,
                        size: 17,
                      ),
                      label: const Text('Clear filters'),
                      style: TextButton.styleFrom(
                        foregroundColor: purple,
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: purple,
                    ),
                  )
                      : errorMessage != null
                      ? buildErrorState()
                      : orders.isEmpty
                      ? buildEmptyState()
                      : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      return buildOrderCard(
                        Map<String, dynamic>.from(
                          orders[index],
                        ),
                      );
                    },
                  ),
                ),
                if (!isLoading && orders.isNotEmpty) buildPagination(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OrderDetailsDialog extends StatefulWidget {
  final int orderId;
  final String Function(dynamic) formatMoney;
  final String Function(dynamic) formatDate;
  final Widget Function(String) statusBadge;
  final Color Function(String) statusColor;
  final Widget Function(String) paymentBadge;
  final Future<void> Function() onUpdated;

  const OrderDetailsDialog({
    super.key,
    required this.orderId,
    required this.formatMoney,
    required this.formatDate,
    required this.statusBadge,
    required this.statusColor,
    required this.paymentBadge,
    required this.onUpdated,
  });

  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  static const Color purple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  Map<String, dynamic>? order;

  bool isLoading = true;
  bool isSaving = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    try {
      final result = await AdminService.getOrderDetails(widget.orderId);

      if (!mounted) return;

      setState(() {
        order = result;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> cancelOrder() async {
    if (order == null || isSaving) return;

    final currentStatus = order!['status']?.toString() ?? '';

    if (currentStatus == 'Cancelled' || currentStatus == 'Delivered') {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Cancel order?',
            style: TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            'Are you sure you want to cancel this order? '
                'This action will restore the ordered product stock.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Keep Order',
                style: TextStyle(color: mutedText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Cancel Order'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => isSaving = true);

    try {
      final result = await AdminService.updateOrderStatus(
        widget.orderId,
        'Cancelled',
      );

      if (!mounted) return;

      setState(() {
        order = result;
        isSaving = false;
      });

      await widget.onUpdated();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order cancelled successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not cancel order: $e'),
        ),
      );
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 11),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 19,
            decoration: BoxDecoration(
              color: purple,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: darkPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget detailRow(String label, dynamic value) {
    final displayValue =
    value?.toString().isNotEmpty == true ? value.toString() : '-';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 350;

          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: constraints.maxWidth < 450 ? 115 : 145,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  displayValue,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget buildItems() {
    final items = List<dynamic>.from(order?['items'] ?? []);

    if (items.isEmpty) {
      return const Text(
        'No order items found.',
        style: TextStyle(color: mutedText, fontSize: 13),
      );
    }

    return Column(
      children: items.map((rawItem) {
        final item = Map<String, dynamic>.from(rawItem);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7FD),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: borderColor),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 350;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: lavender,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: item['image_url'] != null &&
                        item['image_url'].toString().isNotEmpty
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        item['image_url'].toString(),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.shopping_bag_outlined,
                            color: purple,
                          );
                        },
                      ),
                    )
                        : const Icon(
                      Icons.shopping_bag_outlined,
                      color: purple,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['product_name']?.toString() ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${widget.formatMoney(item['price'])} × '
                              '${item['quantity']}',
                          style: const TextStyle(
                            color: mutedText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    Text(
                      widget.formatMoney(item['subtotal']),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: darkPurple,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      }).toList(),
    );
  }

  Widget buildHistory() {
    final history = List<dynamic>.from(order?['history'] ?? []);

    if (history.isEmpty) {
      return const Text(
        'No status history available.',
        style: TextStyle(
          color: mutedText,
          fontSize: 13,
        ),
      );
    }

    return Column(
      children: history.map((rawEntry) {
        final entry = Map<String, dynamic>.from(rawEntry);
        final status = entry['status']?.toString() ?? '-';

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 27,
                height: 27,
                decoration: BoxDecoration(
                  color: widget.statusColor(status).withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.circle,
                    size: 9,
                    color: widget.statusColor(status),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    widget.statusBadge(status),
                    const SizedBox(height: 6),
                    Text(
                      entry['description']?.toString() ?? '',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.formatDate(entry['created_at']),
                      style: const TextStyle(
                        color: mutedText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget buildOrderStatusSection() {
    final status = order?['status']?.toString() ?? 'Unknown';
    final canCancel = status != 'Cancelled' && status != 'Delivered';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Order Delivery Status'),
        widget.statusBadge(status),
        const SizedBox(height: 9),
        const Text(
          'Delivery progress is managed automatically through seller '
              'fulfillment updates. You cannot manually change this status.',
          style: TextStyle(
            fontSize: 12,
            color: mutedText,
            height: 1.5,
          ),
        ),
        if (canCancel) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : cancelOrder,
              icon: const Icon(Icons.cancel_outlined, size: 19),
              label: const Text('Cancel Order'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFEEEE),
                foregroundColor: Colors.red.shade700,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: Colors.red.withOpacity(0.15),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget buildPaymentSection() {
    final paymentStatus =
        order?['payment_status']?.toString() ?? 'Pending';
    final paymentType =
        order?['payment_type']?.toString() ?? '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Payment Details'),
        detailRow('Payment method', paymentType),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 350) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payment status',
                      style: TextStyle(
                        color: mutedText,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    widget.paymentBadge(paymentStatus),
                  ],
                );
              }

              return Row(
                children: [
                  const SizedBox(
                    width: 145,
                    child: Text(
                      'Payment status',
                      style: TextStyle(
                        color: mutedText,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  widget.paymentBadge(paymentStatus),
                ],
              );
            },
          ),
        ),
        if (paymentType.toLowerCase().contains('cash')) ...[
          const SizedBox(height: 6),
          const Text(
            'Cash collection is confirmed by the seller. '
                'Payment status is view-only for administrators.',
            style: TextStyle(
              color: mutedText,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget buildDialogHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: purple,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Details',
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Order ${order!['order_number']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: darkPurple,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
            color: mutedText,
          ),
        ],
      ),
    );
  }

  Widget buildDialogContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 5, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Order Information'),
          detailRow(
            'Order number',
            order!['order_number'],
          ),
          detailRow(
            'Order date',
            widget.formatDate(order!['created_at']),
          ),
          detailRow(
            'Customer ID',
            order!['user_id'],
          ),
          sectionTitle('Customer & Delivery'),
          detailRow(
            'Customer',
            order!['full_name'],
          ),
          detailRow('Phone', order!['phone']),
          detailRow(
            'Address',
            order!['address_line'],
          ),
          detailRow('City', order!['city']),
          detailRow('State', order!['state']),
          detailRow('Postal code', order!['postal_code']),
          sectionTitle('Ordered Products'),
          buildItems(),
          buildPaymentSection(),
          sectionTitle('Payment & Amount'),
          detailRow(
            'Subtotal',
            widget.formatMoney(order!['subtotal']),
          ),
          detailRow(
            'Delivery fee',
            widget.formatMoney(order!['delivery_fee']),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: borderColor),
          ),
          detailRow(
            'Total',
            widget.formatMoney(order!['total']),
          ),
          if (order!['cancellation_reason'] != null)
            detailRow(
              'Cancellation reason',
              order!['cancellation_reason'],
            ),
          buildOrderStatusSection(),
          sectionTitle('Order Status History'),
          buildHistory(),
        ],
      ),
    );
  }

  Widget buildDialogBody() {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(color: purple),
        ),
      );
    }

    if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () {
                setState(() => isLoading = true);
                loadDetails();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (order == null) {
      return const Padding(
        padding: EdgeInsets.all(25),
        child: Text('Order not found'),
      );
    }

    return Column(
      children: [
        buildDialogHeader(),
        const Divider(height: 1, color: borderColor),
        Expanded(
          child: buildDialogContent(),
        ),
        if (isSaving) ...[
          const LinearProgressIndicator(
            color: purple,
            minHeight: 3,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      backgroundColor: Colors.white,
      elevation: 12,
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth < 600 ? 12 : 30,
        vertical: 18,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 720,
          maxHeight: screenHeight * 0.92,
        ),
        child: buildDialogBody(),
      ),
    );
  }
}
