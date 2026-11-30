
import 'package:flutter/material.dart';

import '../models/seller_order_model.dart';
import '../services/seller_order_service.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  State<SellerOrdersScreen> createState() =>
      _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color pageBackground = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  List<SellerOrderModel> orders = [];
  bool isLoading = true;
  String selectedStatus = 'All';
  String? errorMessage;

  final Color purple = primaryPurple;

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await SellerOrderService.getOrders(
        status: selectedStatus,
      );

      final List data = response['items'] ?? [];

      orders = data.map((item) {
        return SellerOrderModel.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    } catch (e) {
      errorMessage = e.toString();
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
      case 'completed':
        return const Color(0xFF218653);
      case 'cancelled':
      case 'rejected':
        return const Color(0xFFD34C55);
      case 'shipped':
        return const Color(0xFF3478C5);
      case 'processing':
      case 'accepted':
      case 'confirmed':
        return const Color(0xFFD58A27);
      default:
        return const Color(0xFF81758F);
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    return '${date.day}/${date.month}/${date.year}';
  }

  Future<String?> askForText({
    required String title,
    required String hint,
    required String buttonText,
  }) async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: pageBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: borderColor,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: borderColor,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: primaryPurple,
                  width: 1.5,
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: mutedText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Text(buttonText),
            ),
          ],
        );
      },
    );

    controller.dispose();
    return result;
  }

  Future<Map<String, String>?> askShippingDetails() async {
    final courierController = TextEditingController();
    final trackingController = TextEditingController();

    final result =
    await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Shipping Details',
            style: TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: courierController,
                decoration: InputDecoration(
                  labelText: 'Courier Name',
                  hintText: 'e.g. TCS',
                  prefixIcon: const Icon(
                    Icons.local_shipping_outlined,
                    color: primaryPurple,
                  ),
                  filled: true,
                  fillColor: pageBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: borderColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 13),
              TextField(
                controller: trackingController,
                decoration: InputDecoration(
                  labelText: 'Tracking Number',
                  hintText: 'Enter tracking number',
                  prefixIcon: const Icon(
                    Icons.qr_code_2_rounded,
                    color: primaryPurple,
                  ),
                  filled: true,
                  fillColor: pageBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: borderColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: mutedText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (courierController.text.trim().isEmpty ||
                    trackingController.text.trim().isEmpty) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  {
                    'courier_name':
                    courierController.text.trim(),
                    'tracking_number':
                    trackingController.text.trim(),
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text('Confirm Shipping'),
            ),
          ],
        );
      },
    );

    courierController.dispose();
    trackingController.dispose();

    return result;
  }

  Future<void> openOrderDetails(
      SellerOrderModel order,
      ) async {
    Map<String, dynamic>? fulfillment;

    try {
      fulfillment =
      await SellerOrderService.getFulfillment(
        order.orderId,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not load fulfillment details: $e',
          ),
        ),
      );
      return;
    }

    if (!mounted) return;

    bool updating = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final currentStatus =
            (fulfillment?['seller_status'] ?? 'pending')
                .toString()
                .toLowerCase();

            final codStatus =
            (fulfillment?['cod_payment_status'] ?? 'pending')
                .toString()
                .toLowerCase();

            final paymentStatus =
            (fulfillment?['payment_status'] ??
                order.paymentStatus ??
                'Unavailable')
                .toString();

            Future<void> updateStatus(
                String newStatus, {
                  String? rejectionReason,
                  String? courierName,
                  String? trackingNumber,
                }) async {
              setModalState(() {
                updating = true;
              });

              try {
                final response =
                await SellerOrderService.updateFulfillment(
                  orderId: order.orderId,
                  status: newStatus,
                  rejectionReason: rejectionReason,
                  courierName: courierName,
                  trackingNumber: trackingNumber,
                );

                fulfillment = response;

                setModalState(() {
                  updating = false;
                });

                if (mounted) {
                  ScaffoldMessenger.of(this.context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        'Order status updated to '
                            '${newStatus.toUpperCase()}',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                setModalState(() {
                  updating = false;
                });

                if (mounted) {
                  ScaffoldMessenger.of(this.context)
                      .showSnackBar(
                    SnackBar(
                      content: Text('Update failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            }

            Future<void> updateCODPayment(
                String newPaymentStatus,
                ) async {
              setModalState(() {
                updating = true;
              });

              try {
                final response =
                await SellerOrderService.updateCODPayment(
                  orderId: order.orderId,
                  status: newPaymentStatus,
                );

                fulfillment = response;

                setModalState(() {
                  updating = false;
                });

                if (mounted) {
                  ScaffoldMessenger.of(this.context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        newPaymentStatus == 'collected'
                            ? 'Cash collection confirmed.'
                            : 'Cash marked as not received.',
                      ),
                      backgroundColor:
                      newPaymentStatus == 'collected'
                          ? Colors.green
                          : Colors.orange,
                    ),
                  );

                  loadOrders();
                }
              } catch (e) {
                setModalState(() {
                  updating = false;
                });

                if (mounted) {
                  ScaffoldMessenger.of(this.context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        'COD update failed: $e',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            }

            Widget actionButton({
              required String label,
              required Color color,
              required VoidCallback onPressed,
            }) {
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: updating ? null : onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                    color.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: updating
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }

            return Container(
              constraints: BoxConstraints(
                maxHeight:
                MediaQuery.of(context).size.height * 0.93,
              ),
              decoration: const BoxDecoration(
                color: pageBackground,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(27),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    19,
                    12,
                    19,
                    MediaQuery.of(context).viewInsets.bottom + 16,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(
                          child: Container(
                            width: 43,
                            height: 5,
                            decoration: BoxDecoration(
                              color: borderColor,
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 21),

                        // ORDER HEADER
                        Container(
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF8D50C4),
                                Color(0xFF63309B),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.receipt_long_rounded,
                                  color: Colors.white,
                                  size: 25,
                                ),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Order #${order.orderId}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Order details and fulfillment',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.85),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _statusBadge(
                                currentStatus,
                                compact: true,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 19),

                        _sectionTitle(
                          'Order Information',
                          Icons.info_outline_rounded,
                        ),
                        const SizedBox(height: 10),

                        _informationCard(
                          children: [
                            _detailRow(
                              'Order Status',
                              order.status,
                            ),
                            _detailRow(
                              'Seller Fulfillment',
                              currentStatus.toUpperCase(),
                            ),
                            _detailRow(
                              'Payment Status',
                              paymentStatus,
                            ),
                            _detailRow(
                              'COD Collection',
                              codStatus
                                  .replaceAll('_', ' ')
                                  .toUpperCase(),
                            ),
                            _detailRow(
                              'Order Date',
                              formatDate(order.createdAt),
                            ),
                            if (fulfillment?['courier_name'] != null)
                              _detailRow(
                                'Courier',
                                fulfillment!['courier_name']
                                    .toString(),
                              ),
                            if (fulfillment?['tracking_number'] !=
                                null)
                              _detailRow(
                                'Tracking Number',
                                fulfillment!['tracking_number']
                                    .toString(),
                              ),
                            if (fulfillment?['rejection_reason'] !=
                                null)
                              _detailRow(
                                'Rejection Reason',
                                fulfillment!['rejection_reason']
                                    .toString(),
                              ),
                          ],
                        ),

                        const SizedBox(height: 21),

                        _sectionTitle(
                          'Your Products',
                          Icons.shopping_bag_outlined,
                        ),
                        const SizedBox(height: 10),

                        _informationCard(
                          children: [
                            ...order.items.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 13,
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius:
                                      BorderRadius.circular(12),
                                      child: item.imageUrl != null &&
                                          item.imageUrl!.isNotEmpty
                                          ? Image.network(
                                        item.imageUrl!,
                                        width: 58,
                                        height: 58,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (_, __, ___) =>
                                            _imagePlaceholder(),
                                      )
                                          : _imagePlaceholder(),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.productName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: darkPurple,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            'Rs. ${item.price.toStringAsFixed(2)} × ${item.quantity}',
                                            style: const TextStyle(
                                              color: mutedText,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'Rs. ${item.subtotal.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: darkPurple,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const Divider(color: borderColor),
                            _detailRow(
                              'Your Items Subtotal',
                              'Rs. ${order.sellerSubtotal.toStringAsFixed(2)}',
                              bold: true,
                            ),
                          ],
                        ),

                        // COD CONFIRMATION
                        if (currentStatus == 'delivered') ...[
                          const SizedBox(height: 21),
                          _sectionTitle(
                            'Cash on Delivery',
                            Icons.payments_outlined,
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E9),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFF1DCA9),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Cash Collection Confirmation',
                                  style: TextStyle(
                                    color: Color(0xFF94651B),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'After the courier/customer payment, '
                                      'confirm whether you received the cash.',
                                  style: TextStyle(
                                    color: Color(0xFF947B50),
                                    fontSize: 12,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                actionButton(
                                  label: 'Confirm Cash Received',
                                  color: Colors.green,
                                  onPressed: () {
                                    updateCODPayment('collected');
                                  },
                                ),
                                const SizedBox(height: 8),
                                actionButton(
                                  label: 'Cash Not Received',
                                  color: Colors.orange,
                                  onPressed: () {
                                    updateCODPayment('not_received');
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 21),

                        _sectionTitle(
                          'Manage Fulfillment',
                          Icons.local_shipping_outlined,
                        ),
                        const SizedBox(height: 10),

                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              if (currentStatus == 'pending') ...[
                                actionButton(
                                  label: 'Accept Order',
                                  color: const Color(0xFF218653),
                                  onPressed: () {
                                    updateStatus('accepted');
                                  },
                                ),
                                const SizedBox(height: 9),
                                actionButton(
                                  label: 'Reject Order',
                                  color: const Color(0xFFD34C55),
                                  onPressed: () async {
                                    final reason = await askForText(
                                      title: 'Reject Order',
                                      hint: 'Enter rejection reason',
                                      buttonText: 'Reject Order',
                                    );

                                    if (reason == null ||
                                        reason.isEmpty) {
                                      return;
                                    }

                                    await updateStatus(
                                      'rejected',
                                      rejectionReason: reason,
                                    );
                                  },
                                ),
                              ],
                              if (currentStatus == 'accepted')
                                actionButton(
                                  label: 'Start Processing',
                                  color: const Color(0xFFD58A27),
                                  onPressed: () {
                                    updateStatus('processing');
                                  },
                                ),
                              if (currentStatus == 'processing')
                                actionButton(
                                  label: 'Ship Order',
                                  color: const Color(0xFF3478C5),
                                  onPressed: () async {
                                    final details =
                                    await askShippingDetails();

                                    if (details == null) return;

                                    await updateStatus(
                                      'shipped',
                                      courierName:
                                      details['courier_name'],
                                      trackingNumber:
                                      details['tracking_number'],
                                    );
                                  },
                                ),
                              if (currentStatus == 'shipped')
                                actionButton(
                                  label: 'Mark as Delivered',
                                  color: const Color(0xFF218653),
                                  onPressed: () {
                                    updateStatus('delivered');
                                  },
                                ),
                              if (currentStatus == 'delivered' ||
                                  currentStatus == 'rejected' ||
                                  currentStatus == 'cancelled')
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: lavender,
                                    borderRadius:
                                    BorderRadius.circular(13),
                                  ),
                                  child: Text(
                                    currentStatus == 'delivered'
                                        ? 'This fulfillment is DELIVERED. '
                                        'You can confirm COD collection above.'
                                        : 'This fulfillment is '
                                        '${currentStatus.toUpperCase()}. '
                                        'No further actions are available.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: darkPurple,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (mounted) {
      loadOrders();
    }
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 33,
          height: 33,
          decoration: BoxDecoration(
            color: lavender,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: primaryPurple,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _informationCard({
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _statusBadge(
      String status, {
        bool compact = false,
      }) {
    final color = statusColor(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 10,
        vertical: compact ? 6 : 5,
      ),
      decoration: BoxDecoration(
        color: compact
            ? Colors.white.withOpacity(0.17)
            : color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: compact
              ? Colors.white.withOpacity(0.25)
              : color.withOpacity(0.2),
        ),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: compact ? Colors.white : color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _detailRow(
      String title,
      String value, {
        bool bold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: darkPurple,
                fontWeight:
                bold ? FontWeight.w900 : FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: lavender,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.image_outlined,
        color: primaryPurple,
        size: 25,
      ),
    );
  }

  Widget _filterDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: selectedStatus,
        decoration: const InputDecoration(
          labelText: 'Filter by order status',
          labelStyle: TextStyle(
            color: mutedText,
            fontSize: 12,
          ),
          prefixIcon: Icon(
            Icons.filter_list_rounded,
            color: primaryPurple,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
        ),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(14),
        items: [
          'All',
          'pending',
          'processing',
          'confirmed',
          'shipped',
          'delivered',
          'cancelled',
        ].map((status) {
          return DropdownMenuItem(
            value: status,
            child: Text(
              status == 'All'
                  ? 'All Orders'
                  : status[0].toUpperCase() +
                  status.substring(1),
              style: const TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value == null) return;

          setState(() {
            selectedStatus = value;
          });

          loadOrders();
        },
      ),
    );
  }

  Widget _orderCard(SellerOrderModel order) {
    final color = statusColor(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.065),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => openOrderDetails(order),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: lavender,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      color: primaryPurple,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.orderId}',
                          style: const TextStyle(
                            color: darkPurple,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatDate(order.createdAt),
                          style: const TextStyle(
                            color: mutedText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _statusBadge(order.status),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF7FD),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 17,
                      color: primaryPurple,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${order.items.length} product line(s)',
                        style: const TextStyle(
                          color: mutedText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      'Rs. ${order.sellerSubtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: darkPurple,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      order.status.toUpperCase(),
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Text(
                    'Manage order',
                    style: TextStyle(
                      color: primaryPurple,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: primaryPurple,
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(27),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: primaryPurple.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 83,
              height: 83,
              decoration: const BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 42,
                color: primaryPurple,
              ),
            ),
            const SizedBox(height: 17),
            const Text(
              'No orders found',
              style: TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'New customer orders will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 45,
                color: Color(0xFFD34C55),
              ),
              const SizedBox(height: 12),
              const Text(
                'Could not load orders',
                style: TextStyle(
                  color: darkPurple,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: loadOrders,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.w900,
            fontSize: 19,
          ),
        ),
        backgroundColor: pageBackground,
        foregroundColor: darkPurple,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loadOrders,
            tooltip: 'Refresh orders',
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryPurple,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                17,
                8,
                17,
                12,
              ),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF8D50C4),
                          Color(0xFF63309B),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(21),
                      boxShadow: [
                        BoxShadow(
                          color: primaryPurple.withOpacity(0.19),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Order Management',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Track, process and manage '
                                    'your customer orders.',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 11,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.local_shipping_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 17),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Customer Orders',
                          style: TextStyle(
                            color: darkPurple,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${orders.length} orders',
                          style: const TextStyle(
                            color: darkPurple,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _filterDropdown(),
                ],
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(
                  color: primaryPurple,
                ),
              )
                  : errorMessage != null
                  ? _errorState()
                  : orders.isEmpty
                  ? _emptyState()
                  : RefreshIndicator(
                color: primaryPurple,
                onRefresh: loadOrders,
                child: ListView.builder(
                  physics:
                  const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    17,
                    5,
                    17,
                    20,
                  ),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    return _orderCard(orders[index]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
