
import 'package:flutter/material.dart';
import '../data/cart_store.dart';
import '../services/address_service.dart';
import '../services/payment_service.dart';
import '../services/api_service.dart';
import '../../config/api_config.dart';
import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem>? selectedItems;

  const CheckoutScreen({
    super.key,
    this.selectedItems,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final Color primaryColor = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color borderPurple = const Color(0xFFDCC5F2);
  final Color background = const Color(0xFFFBF9FE);
  final Color secondaryText = const Color(0xFF81758F);

  final double deliveryFee = 200;

  List<Map<String, dynamic>> addresses = [];
  List<Map<String, dynamic>> paymentMethods = [];

  int? selectedAddressId;
  int? selectedPaymentMethodId;

  String paymentType = 'Cash on Delivery';

  bool isLoading = true;
  bool isPlacingOrder = false;
  String? error;

  List<CartItem> get checkoutItems {
    return widget.selectedItems ?? CartStore.instance.items.value;
  }

  double get subtotal {
    return checkoutItems.fold<double>(
      0,
          (sum, item) => sum + (item.product.price * item.quantity),
    );
  }

  double get total => subtotal + deliveryFee;

  @override
  void initState() {
    super.initState();
    loadCheckoutData();
  }

  Future<void> loadCheckoutData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final results = await Future.wait([
        AddressService.getAddresses(),
        PaymentService.getPaymentMethods(),
      ]);

      if (!mounted) return;

      final loadedAddresses =
      results[0] as List<Map<String, dynamic>>;
      final loadedPaymentMethods =
      results[1] as List<Map<String, dynamic>>;

      setState(() {
        addresses = loadedAddresses;
        paymentMethods = loadedPaymentMethods;

        if (!addresses.any(
              (address) => address['id'] == selectedAddressId,
        )) {
          selectedAddressId = null;

          if (addresses.isNotEmpty) {
            final defaultAddress = addresses.firstWhere(
                  (address) => address['is_default'] == true,
              orElse: () => addresses.first,
            );

            selectedAddressId =
                (defaultAddress['id'] as num).toInt();
          }
        }

        if (!paymentMethods.any(
              (method) => method['id'] == selectedPaymentMethodId,
        )) {
          selectedPaymentMethodId = null;

          if (paymentMethods.isNotEmpty) {
            final defaultPayment = paymentMethods.firstWhere(
                  (method) => method['is_default'] == true,
              orElse: () => paymentMethods.first,
            );

            selectedPaymentMethodId =
                (defaultPayment['id'] as num).toInt();
          }
        }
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

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, top: 21),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: darkPurple,
        ),
      ),
    );
  }

  Widget addressCard(Map<String, dynamic> address) {
    final addressId = (address['id'] as num).toInt();
    final selected = selectedAddressId == addressId;

    final addressText = [
      address['address_line'],
      address['city'],
      address['state'],
      address['postal_code'],
    ]
        .where(
          (value) => value != null && value.toString().isNotEmpty,
    )
        .join(', ');

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedAddressId = addressId;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? lavender : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? primaryColor : borderPurple,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(
                selected ? 0.10 : 0.05,
              ),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: primaryColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${address['address_type']} - ${address['full_name']}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    address['phone'] ?? '',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    addressText,
                    style: TextStyle(
                      color: secondaryText,
                      height: 1.5,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (address['is_default'] == true)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderPurple),
                ),
                child: Text(
                  'Default',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget paymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final selected = paymentType == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          paymentType = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? primaryColor : borderPurple,
            width: selected ? 1.6 : 1,
          ),
          color: selected ? lavender : Colors.white,
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.06),
              blurRadius: 11,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryColor),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? primaryColor : secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget savedCardSelector() {
    if (paymentMethods.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderPurple),
          ),
          child: Text(
            'No saved cards available. Add a card from Payment Methods first.',
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    return Column(
      children: paymentMethods.map((method) {
        final methodId = (method['id'] as num).toInt();
        final selected = selectedPaymentMethodId == methodId;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedPaymentMethodId = methodId;
            });
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: selected ? lavender : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: selected ? primaryColor : borderPurple,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.credit_card, color: primaryColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${method['card_brand']} ending ${method['last_four_digits']}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: darkPurple,
                    ),
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: primaryColor,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildOrderSummary(List<CartItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle('Order Summary'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderPurple),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.07),
                blurRadius: 13,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              ...items.map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          ApiConfig.getImageUrl(item.product.image),
                          width: 65,
                          height: 65,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 65,
                              height: 65,
                              color: const Color(0xFFF7F2FC),
                              child: Icon(
                                Icons.image_not_supported,
                                color: primaryColor,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: darkPurple,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Quantity: ${item.quantity}',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Rs. ${(item.product.price * item.quantity).toStringAsFixed(0)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: darkPurple,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              Divider(color: borderPurple, height: 25),
              buildPriceRow('Subtotal', subtotal),
              const SizedBox(height: 12),
              buildPriceRow('Delivery Fee', deliveryFee),
              Divider(color: borderPurple, height: 27),
              buildPriceRow('Total', total, isTotal: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildPriceRow(
      String title,
      double amount, {
        bool isTotal = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? darkPurple : secondaryText,
          ),
        ),
        Text(
          'Rs. ${amount.toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: isTotal ? 21 : 14,
            fontWeight: FontWeight.bold,
            color: isTotal ? primaryColor : darkPurple,
          ),
        ),
      ],
    );
  }

  Future<void> placeOrder() async {
    if (isPlacingOrder) return;

    final itemsToOrder = checkoutItems;

    if (itemsToOrder.isEmpty) {
      showMessage('Please select at least one product.');
      return;
    }

    if (selectedAddressId == null) {
      showMessage('Please add and select a delivery address.');
      return;
    }

    if (paymentType == 'Card' &&
        selectedPaymentMethodId == null) {
      showMessage('Please select a saved card.');
      return;
    }

    final selectedProductIds = <int>[];

    for (final item in itemsToOrder) {
      final id = int.tryParse(item.product.id);

      if (id == null) {
        showMessage('Invalid product ID: ${item.product.id}');
        return;
      }

      selectedProductIds.add(id);
    }

    setState(() {
      isPlacingOrder = true;
    });

    try {
      final response = await ApiService.post(
        '/checkout',
        body: {
          'address_id': selectedAddressId,
          'payment_type': paymentType,
          'payment_method_id':
          paymentType == 'Card' ? selectedPaymentMethodId : null,
          'selected_product_ids': selectedProductIds,
        },
      );

      if (response is! Map) {
        throw Exception('Invalid order response.');
      }

      final order = Map<String, dynamic>.from(response);

      // Reload the cart so unselected products remain visible.
      await CartStore.instance.loadCart();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) =>
              OrderConfirmationScreen(order: order),
        ),
            (route) => route.isFirst,
      );
    } catch (e) {
      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPlacingOrder = false;
        });
      }
    }
  }

  Widget emptyCheckout() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              color: lavender,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 55,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            'No selected products to checkout',
            style: TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Back to Cart'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          'Checkout',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        foregroundColor: darkPurple,
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(
          color: primaryColor,
        ),
      )
          : error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 50,
                color: primaryColor,
              ),
              const SizedBox(height: 15),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: secondaryText),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: loadCheckoutData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      )
          : ValueListenableBuilder<List<CartItem>>(
        valueListenable: CartStore.instance.items,
        builder: (context, cartItems, child) {
          final items = checkoutItems;

          if (items.isEmpty) {
            return emptyCheckout();
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildSectionTitle('Delivery Address'),
                    if (addresses.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: borderPurple),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.location_off_outlined,
                              color: primaryColor,
                              size: 35,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'You have no saved addresses.',
                              style: TextStyle(
                                color: darkPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/addresses',
                                ).then(
                                      (_) => loadCheckoutData(),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text(
                                'Add Delivery Address',
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...addresses.map(addressCard),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/addresses',
                          ).then(
                                (_) => loadCheckoutData(),
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Manage Addresses'),
                        style: TextButton.styleFrom(
                          foregroundColor: primaryColor,
                        ),
                      ),
                    ),
                    buildSectionTitle('Payment Method'),
                    paymentOption(
                      title: 'Cash on Delivery',
                      subtitle: 'Pay when your order arrives',
                      icon: Icons.money,
                      value: 'Cash on Delivery',
                    ),
                    paymentOption(
                      title: 'Card Payment',
                      subtitle:
                      'Saved card details only; payment gateway not connected',
                      icon: Icons.credit_card,
                      value: 'Card',
                    ),
                    if (paymentType == 'Card')
                      savedCardSelector(),
                    buildOrderSummary(items),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed:
                        isPlacingOrder ? null : placeOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                          Colors.grey.shade300,
                          elevation: 2,
                          shadowColor:
                          primaryColor.withOpacity(0.25),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: isPlacingOrder
                            ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                            : const Text(
                          'Place Order',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
