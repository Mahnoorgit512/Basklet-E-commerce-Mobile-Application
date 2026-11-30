
import 'package:flutter/material.dart';

class OrderConfirmationScreen extends StatelessWidget {
  OrderConfirmationScreen({
    super.key,
    required this.order,
  });

  final Map<String, dynamic> order;

  final Color purple = const Color(0xFF7C3DB5);

  @override
  Widget build(BuildContext context) {
    final orderNumber = order['order_number']?.toString() ?? '';
    final total =
        double.tryParse(order['total']?.toString() ?? '0') ?? 0;
    final paymentType =
        order['payment_type']?.toString() ?? 'Cash on Delivery';
    final status = order['status']?.toString() ?? 'Pending';

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9FE),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 112,
                  width: 112,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0E5FF),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFDCC5F2),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withOpacity(0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF7C3DB5),
                    size: 75,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Thank You!',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF54218B),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your order has been placed successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF81758F),
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFDCC5F2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withOpacity(0.10),
                        blurRadius: 16,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 58,
                        width: 58,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0E5FF),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: purple,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Order Confirmation',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF54218B),
                        ),
                      ),
                      const SizedBox(height: 22),
                      detailRow('Order Number', orderNumber),
                      const Divider(
                        height: 26,
                        color: Color(0xFFEDE4F5),
                      ),
                      detailRow('Order Status', status),
                      const Divider(
                        height: 26,
                        color: Color(0xFFEDE4F5),
                      ),
                      detailRow('Payment Method', paymentType),
                      const Divider(
                        height: 26,
                        color: Color(0xFFEDE4F5),
                      ),
                      detailRow(
                        'Total Amount',
                        'Rs. ${total.toStringAsFixed(0)}',
                        valueColor: purple,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F2FC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Your order details have been saved. You can view your order from My Orders.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Color(0xFF81758F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/home',
                            (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shadowColor: purple.withOpacity(0.25),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'Continue Shopping',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget detailRow(
      String title,
      String value, {
        Color? valueColor,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF81758F),
            fontSize: 14,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: valueColor ?? const Color(0xFF54218B),
            ),
          ),
        ),
      ],
    );
  }
}
